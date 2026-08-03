// main.mm
#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#include "imgui.h"

UIView* g_overlayView = nil;
NSTimer* g_renderTimer = nil;
bool g_imguiReady = false;

// ============================================================
//  Custom UIView для рендеринга ImGui через Core Graphics
// ============================================================
@interface ImGuiOverlayView : UIView
@end

@implementation ImGuiOverlayView

- (void)drawRect:(CGRect)rect {
    if (!g_imguiReady) return;
    
    CGContextRef ctx = UIGraphicsGetCurrentContext();
    if (!ctx) return;
    
    ImDrawData* drawData = ImGui::GetDrawData();
    if (!drawData || drawData->TotalVtxCount == 0) return;
    
    CGContextSaveGState(ctx);
    
    // Переворачиваем координаты (Core Graphics использует левый нижний угол)
    CGContextTranslateCTM(ctx, 0, self.bounds.size.height);
    CGContextScaleCTM(ctx, 1.0, -1.0);
    
    // Рендерим все команды ImGui
    for (int n = 0; n < drawData->CmdListsCount; n++) {
        const ImDrawList* cmdList = drawData->CmdLists[n];
        
        for (int cmd_i = 0; cmd_i < cmdList->CmdBuffer.Size; cmd_i++) {
            const ImDrawCmd* pcmd = &cmdList->CmdBuffer[cmd_i];
            
            // Область обрезки
            if (pcmd->ClipRect.x < self.bounds.size.width &&
                pcmd->ClipRect.y < self.bounds.size.height &&
                pcmd->ClipRect.z > 0 && pcmd->ClipRect.w > 0) {
                
                CGRect clipRect = CGRectMake(
                    pcmd->ClipRect.x,
                    self.bounds.size.height - pcmd->ClipRect.w,
                    pcmd->ClipRect.z - pcmd->ClipRect.x,
                    pcmd->ClipRect.w - pcmd->ClipRect.y
                );
                CGContextClipToRect(ctx, clipRect);
            }
            
            // Рисуем треугольники
            const ImDrawVert* vtx_buffer = cmdList->VtxBuffer.Data + pcmd->IdxOffset;
            const ImDrawIdx* idx_buffer = cmdList->IdxBuffer.Data + pcmd->IdxOffset;
            
            for (unsigned int i = 0; i + 2 < pcmd->ElemCount; i += 3) {
                const ImDrawVert* v0 = &vtx_buffer[idx_buffer[i]];
                const ImDrawVert* v1 = &vtx_buffer[idx_buffer[i+1]];
                const ImDrawVert* v2 = &vtx_buffer[idx_buffer[i+2]];
                
                CGPoint points[3] = {
                    CGPointMake(v0->pos.x, v0->pos.y),
                    CGPointMake(v1->pos.x, v1->pos.y),
                    CGPointMake(v2->pos.x, v2->pos.y)
                };
                
                // Цвет
                ImU32 color = v0->col;
                CGFloat r = ((color >> 0) & 0xFF) / 255.0f;
                CGFloat g = ((color >> 8) & 0xFF) / 255.0f;
                CGFloat b = ((color >> 16) & 0xFF) / 255.0f;
                CGFloat a = ((color >> 24) & 0xFF) / 255.0f;
                
                CGContextSetFillColor(ctx, (CGFloat[]){r, g, b, a});
                CGContextAddLines(ctx, points, 3);
                CGContextFillPath(ctx);
            }
        }
    }
    
    CGContextRestoreGState(ctx);
}

- (void)renderFrame {
    [self setNeedsDisplay];
}

@end

// ============================================================
//  Инициализация
// ============================================================
void setup_overlay() {
    UIApplication* app = [UIApplication sharedApplication];
    UIWindow* window = app.keyWindow ?: app.windows.firstObject;
    if (!window) {
        NSLog(@"[ImGui] ❌ No window found");
        return;
    }
    
    g_overlayView = [[ImGuiOverlayView alloc] initWithFrame:window.bounds];
    g_overlayView.backgroundColor = [UIColor clearColor];
    g_overlayView.userInteractionEnabled = NO;
    g_overlayView.opaque = NO;
    [window addSubview:g_overlayView];
    [window bringSubviewToFront:g_overlayView];
    
    NSLog(@"[ImGui] ✅ Overlay setup complete");
}

void show_alert(NSString* title, NSString* message) {
    dispatch_async(dispatch_get_main_queue(), ^{
        UIAlertController* alert = [UIAlertController 
            alertControllerWithTitle:title
            message:message
            preferredStyle:UIAlertControllerStyleAlert];
        [alert addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
        UIViewController* rootVC = [UIApplication sharedApplication].keyWindow.rootViewController;
        if (rootVC) {
            [rootVC presentViewController:alert animated:YES completion:nil];
        }
    });
}

__attribute__((constructor))
void init_dylib() {
    NSLog(@"[ImGui] ✅ Dylib loaded (no Metal)");
    
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 3 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
        NSLog(@"[ImGui] 🔥 Initializing ImGui (no Metal)...");
        
        IMGUI_CHECKVERSION();
        ImGui::CreateContext();
        ImGuiIO& io = ImGui::GetIO();
        io.IniFilename = nullptr;
        
        // Настройка стиля
        ImGuiStyle& style = ImGui::GetStyle();
        style.WindowRounding = 8.0f;
        style.FrameRounding = 4.0f;
        style.Colors[ImGuiCol_WindowBg] = ImVec4(0.06f, 0.06f, 0.06f, 0.94f);
        
        // Размер экрана
        CGRect screenBounds = [UIScreen mainScreen].bounds;
        io.DisplaySize = ImVec2(screenBounds.size.width, screenBounds.size.height);
        
        // Включаем поддержку тачей
        io.ConfigFlags |= ImGuiConfigFlags_NavEnableTouch;
        
        setup_overlay();
        g_imguiReady = true;
        
        NSLog(@"[ImGui] ✅ ImGui initialized successfully (no Metal)");
        show_alert(@"ImGui (no Metal)", @"✅ ImGui инициализирован без Metal!");
        
        // Запускаем рендер 60 FPS
        g_renderTimer = [NSTimer scheduledTimerWithTimeInterval:1.0/60.0 repeats:YES block:^(NSTimer* timer) {
            if (g_imguiReady && g_overlayView) {
                ImGuiIO& io = ImGui::GetIO();
                io.DeltaTime = 1.0/60.0;
                
                ImGui::NewFrame();
                
                // Тестовое окно
                ImGui::ShowDemoWindow();
                
                ImGui::Render();
                [(ImGuiOverlayView*)g_overlayView renderFrame];
            }
        }];
        
        NSLog(@"[ImGui] ✅ Render loop started");
    });
}

__attribute__((destructor))
void cleanup() {
    if (g_renderTimer) {
        [g_renderTimer invalidate];
        g_renderTimer = nil;
    }
    if (g_overlayView) {
        [g_overlayView removeFromSuperview];
        g_overlayView = nil;
    }
    ImGui::DestroyContext();
    NSLog(@"[ImGui] ❌ Cleanup complete");
}
