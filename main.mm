// main.mm (с Metal)
#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import <Metal/Metal.h>
#import <QuartzCore/CAMetalLayer.h>
#include "imgui.h"
#include "imgui_impl_metal.h"

id<MTLDevice> g_device = nil;
id<MTLCommandQueue> g_commandQueue = nil;
CAMetalLayer* g_metalLayer = nil;
bool g_initialized = false;

void setup_metal() {
    UIApplication* app = [UIApplication sharedApplication];
    UIWindow* window = app.keyWindow ?: app.windows.firstObject;
    if (!window) return;
    
    g_device = MTLCreateSystemDefaultDevice();
    g_commandQueue = [g_device newCommandQueue];
    
    g_metalLayer = [CAMetalLayer layer];
    g_metalLayer.device = g_device;
    g_metalLayer.pixelFormat = MTLPixelFormatBGRA8Unorm;
    g_metalLayer.frame = window.bounds;
    g_metalLayer.opaque = NO;
    [window.layer addSublayer:g_metalLayer];
    
    ImGui_ImplMetal_Init(g_device);
    g_initialized = true;
    NSLog(@"[Test] ✅ Metal initialized");
}

void render_frame() {
    if (!g_initialized || !g_metalLayer) return;
    
    MTLRenderPassDescriptor* desc = [MTLRenderPassDescriptor renderPassDescriptor];
    ImGui_ImplMetal_NewFrame(desc);
    ImGui::NewFrame();
    ImGui::ShowDemoWindow();
    ImGui::Render();
    
    id<CAMetalDrawable> drawable = [g_metalLayer nextDrawable];
    if (!drawable) return;
    
    id<MTLCommandBuffer> cmd = [g_commandQueue commandBuffer];
    desc.colorAttachments[0].texture = drawable.texture;
    desc.colorAttachments[0].loadAction = MTLLoadActionClear;
    desc.colorAttachments[0].clearColor = MTLClearColorMake(0,0,0,0);
    
    id<MTLRenderCommandEncoder> encoder = [cmd renderCommandEncoderWithDescriptor:desc];
    ImGui_ImplMetal_RenderDrawData(ImGui::GetDrawData(), cmd, encoder);
    [encoder endEncoding];
    [cmd presentDrawable:drawable];
    [cmd commit];
}

__attribute__((constructor))
void init() {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 3 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
        setup_metal();
        CADisplayLink* link = [CADisplayLink displayLinkWithTarget:NSClassFromString(@"NSObject") selector:@selector(render_frame)];
        // Для простоты — запустим через таймер
        [NSTimer scheduledTimerWithTimeInterval:1.0/60.0 repeats:YES block:^(NSTimer* timer) {
            render_frame();
        }];
    });
}
