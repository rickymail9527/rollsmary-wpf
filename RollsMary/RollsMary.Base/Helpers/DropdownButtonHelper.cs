using System.Windows;
using System.Windows.Controls;
using WpfControls.Editors;

namespace RollsMary.Base.Helpers {
    public static class DropdownButtonHelper {
        public static bool GetIsTabStop(DependencyObject dp) => (bool)dp.GetValue(DropdownButtonHelper.IsTabStopProperty);
        public static void SetIsTabStop(DependencyObject dp, bool value) => dp.SetValue(DropdownButtonHelper.IsTabStopProperty, value);

        public static readonly DependencyProperty IsTabStopProperty = DependencyProperty.RegisterAttached("IsTabStop", typeof(bool), typeof(DropdownButtonHelper), new FrameworkPropertyMetadata(true, (sender, e) => {
            var combobox = sender as ComboBox;
            if (combobox != null) {
                SetTemplateChildTabStop(combobox, (bool)e.NewValue, "Button");
            }

            var textbox = sender as AutoCompleteTextBox;
            if (textbox != null) {
                SetTemplateChildTabStop(textbox, (bool)e.NewValue, "arrowBtn");
                SetTemplateChildFocus(textbox, "PART_Editor");
            }
        }));

        private static void SetTemplateChildTabStop(Control control, bool value, params string[] childNames) {
            if (control != null && childNames != null) {
                control.Loaded += (sender, e) => SetTabStop(control, value, childNames);
                control.GotFocus += (sender, e) => SetTabStop(control, value, childNames);
                control.IsVisibleChanged += (sener, e) => SetTabStop(control, value, childNames);
                SetTabStop(control, value, childNames);
            }
        }

        private static void SetTabStop(Control control, bool value, params string[] childNames) {
            if (control.IsLoaded && control.Template != null) {
                foreach (var childName in childNames) {
                    var btn = control.Template.FindName(childName, control) as Control;
                    if (btn != null)
                        btn.IsTabStop = value;
                }
            }
        }

        private static void SetTemplateChildFocus(Control control, string childName) {
            if (control != null && !string.IsNullOrWhiteSpace(childName)) {
                control.GotFocus += (sender, e) => {
                    if (e.OriginalSource.Equals(control))
                        (control.Template.FindName(childName, control) as UIElement)?.Focus();
                };
            }
        }
    }
}
