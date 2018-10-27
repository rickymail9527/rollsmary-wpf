using System.Windows;
using System.Windows.Controls;
using System.Windows.Interactivity;
using RollsMary.Share.Global;
using System.Diagnostics;

namespace RollsMary.Base.SystemClass {
    public class TextBoxTouchBehavior : Behavior<TextBox> {
        protected override void OnAttached() {
            AssociatedObject.GotFocus += AssociatedObject_GotFocus;
            AssociatedObject.LostFocus += AssociatedObject_LostFocus;
        }
       
        private void AssociatedObject_GotFocus(object sender, RoutedEventArgs e) {
            if (SysInfo.IsTouchDevice) {
                string progFiles = @"C:\Program Files\Common Files\Microsoft Shared\ink";
                string onScreenKeyboardPath = System.IO.Path.Combine(progFiles, "TabTip.exe");
                Process.Start(onScreenKeyboardPath);
            }
        }

        private void AssociatedObject_LostFocus(object sender, RoutedEventArgs e) {
            if (SysInfo.IsTouchDevice) {
                Process[] oskProcessArray = Process.GetProcessesByName("TabTip");
                foreach (Process onscreenProcess in oskProcessArray) {
                    onscreenProcess.Kill();
                }
            }
        }

        protected override void OnDetaching() {
            AssociatedObject.GotFocus -= AssociatedObject_GotFocus;
        }
    }
}