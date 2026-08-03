// main.mm
#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import <dlfcn.h>
#include "imgui.h"

// Глобальный флаг для отслеживания инициализации
static bool g_imgui_initialized = false;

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
        } else {
            NSLog(@"[TestImGui] ⚠️ No root view controller found");
        }
    });
}

__attribute__((constructor))
void init_dylib() {
    NSLog(@"====================================");
    NSLog(@"[TestImGui] ✅ DYLIB LOADED");
    NSLog(@"[TestImGui] 📱 Device: %@", [[UIDevice currentDevice] name]);
    NSLog(@"[TestImGui] 📲 iOS Version: %@", [[UIDevice currentDevice] systemVersion]);
    NSLog(@"====================================");
    
    // Показываем уведомление о загрузке
    show_alert(@"TestImGui", @"✅ Dylib загружен! Инициализация ImGui...");
    
    // Ждём 3 секунды перед инициализацией ImGui
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 3 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
        NSLog(@"[TestImGui] 🔥 Initializing ImGui...");
        
        @try {
            IMGUI_CHECKVERSION();
            ImGui::CreateContext();
            ImGuiIO& io = ImGui::GetIO();
            io.IniFilename = nullptr;
            io.DisplaySize = ImVec2(1170, 2532); // Примерный размер экрана
            
            // Настройка стиля
            ImGuiStyle& style = ImGui::GetStyle();
            style.WindowRounding = 8.0f;
            style.FrameRounding = 4.0f;
            style.Colors[ImGuiCol_WindowBg] = ImVec4(0.06f, 0.06f, 0.06f, 0.94f);
            
            g_imgui_initialized = true;
            
            NSLog(@"[TestImGui] ✅ ImGui initialized successfully!");
            show_alert(@"TestImGui", @"✅ ImGui инициализирован успешно!");
            
        } @catch (NSException* exception) {
            NSLog(@"[TestImGui] ❌ Exception: %@", exception);
            show_alert(@"TestImGui", [NSString stringWithFormat:@"❌ Ошибка: %@", exception.reason]);
        }
    });
}

__attribute__((destructor))
void cleanup_dylib() {
    NSLog(@"[TestImGui] ❌ Dylib unloading...");
    if (g_imgui_initialized) {
        ImGui::DestroyContext();
        NSLog(@"[TestImGui] ✅ ImGui context destroyed");
    }
}
