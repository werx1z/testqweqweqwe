// main.mm
#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import <Metal/Metal.h>
#import <QuartzCore/CAMetalLayer.h>
#include "imgui.h"
#include "imgui_impl_metal.h"

id<MTLDevice> g_device = nil;
id<MTLCommandQueue> g_commandQueue = nil;
CAMetalLayer* g_metalLayer = nil;
UIWindow* g_window = nil;
bool g_initialized = false;
NSTimer* g_renderTimer = nil;

void setup_metal() {
    UIApplication* app = [UIApplication sharedApplication];
    g_window = app.keyWindow ?: app.windows.firstObject;
    if (!g_window) {
        NSLog(@"[Test] ❌ No window found");
        return;
    }
    
    g_device = MTLCreateSystemDefaultDevice();
    g_commandQueue = [g_device newCommandQueue];
    
    g_metalLayer = [CAMetalLayer layer];
    g_metalLayer.device = g_device;
    g_metalLayer.pixelFormat = MTLPixelFormatBGRA8Unorm;
    g_metalLayer.frame = g_window.bounds;
    g_metalLayer.opaque = NO;
    g_metalLayer.backgroundColor = CGColorCreate(CGColorSpaceCreateDeviceRGB(), (CGFloat[]){0, 0, 0, 0});
    [g_window.layer addSublayer:g_metalLayer];
    [g_window bringSubviewToFront:g_window];
    
    ImGui_ImplMetal_Init(g_device);
    
    g_initialized = true;
    NSLog(@"[Test] ✅ Metal + ImGui initialized");
}

void render_frame() {
    if (!g_initialized || !g_metalLayer) return;
    
    @try {
        MTLRenderPassDescriptor* desc = [MTLRenderPassDescriptor renderPassDescriptor];
        ImGui_ImplMetal_NewFrame(desc);
        ImGui::NewFrame();
        
        // Показываем тестовое окно ImGui
        ImGui::ShowDemoWindow();
        
        ImGui::Render();
        
        id<CAMetalDrawable> drawable = [g_metalLayer nextDrawable];
        if (!drawable) return;
        
        id<MTLCommandBuffer> cmd = [g_commandQueue commandBuffer];
        desc.colorAttachments[0].texture = drawable.texture;
        desc.colorAttachments[0].loadAction = MTLLoadActionClear;
        desc.colorAttachments[0].clearColor = MTLClearColorMake(0, 0, 0, 0);
        desc.colorAttachments[0].storeAction = MTLStoreActionStore;
        
        id<MTLRenderCommandEncoder> encoder = [cmd renderCommandEncoderWithDescriptor:desc];
        ImGui_ImplMetal_RenderDrawData(ImGui::GetDrawData(), cmd, encoder);
        [encoder endEncoding];
        [cmd presentDrawable:drawable];
        [cmd commit];
    } @catch (NSException* e) {
        NSLog(@"[Test] ❌ Render exception: %@", e);
    }
}

__attribute__((constructor))
void init_dylib() {
    NSLog(@"[Test] ✅ Dylib loaded with Metal");
    
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 3 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
        NSLog(@"[Test] 🔥 Initializing Metal + ImGui...");
        
        IMGUI_CHECKVERSION();
        ImGui::CreateContext();
        ImGuiIO& io = ImGui::GetIO();
        io.IniFilename = nullptr;
        io.DisplaySize = ImVec2([UIScreen mainScreen].bounds.size.width, [UIScreen mainScreen].bounds.size.height);
        
        setup_metal();
        
        if (g_initialized) {
            // Запускаем рендер 60 FPS
            g_renderTimer = [NSTimer scheduledTimerWithTimeInterval:1.0/60.0 repeats:YES block:^(NSTimer* timer) {
                render_frame();
            }];
            
            // Показываем уведомление об успехе
            dispatch_async(dispatch_get_main_queue(), ^{
                UIAlertController* alert = [UIAlertController 
                    alertControllerWithTitle:@"TestImGui + Metal"
                    message:@"✅ ImGui + Metal инициализированы успешно!"
                    preferredStyle:UIAlertControllerStyleAlert];
                [alert addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
                UIViewController* rootVC = [UIApplication sharedApplication].keyWindow.rootViewController;
                if (rootVC) {
                    [rootVC presentViewController:alert animated:YES completion:nil];
                }
            });
            
            NSLog(@"[Test] ✅ Render loop started");
        }
    });
}

__attribute__((destructor))
void cleanup() {
    if (g_renderTimer) {
        [g_renderTimer invalidate];
        g_renderTimer = nil;
    }
    ImGui_ImplMetal_Shutdown();
    ImGui::DestroyContext();
    NSLog(@"[Test] ❌ Cleanup complete");
}
