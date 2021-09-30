using System.Reflection;
using System.Windows;
using System.Windows.Controls;

namespace RollsMary.Base.SystemClass {

    public class WebBrowserBehavior {

        public static readonly DependencyProperty HtmlProperty = DependencyProperty.RegisterAttached(
        "Html",
        typeof(string),
        typeof(WebBrowserBehavior),
        new FrameworkPropertyMetadata(OnHtmlChanged));

        [AttachedPropertyBrowsableForType(typeof(WebBrowser))]
        public static string GetHtml(WebBrowser d) {
            return (string)d.GetValue(HtmlProperty);
        }

        public static void SetHtml(WebBrowser d, string value) {
            d.SetValue(HtmlProperty, value);
        }

        private static void OnHtmlChanged(DependencyObject dependencyObject, DependencyPropertyChangedEventArgs e) {
            WebBrowser webBrowser = dependencyObject as WebBrowser;
            if (webBrowser != null)
                webBrowser.NavigateToString(e.NewValue as string ?? "&nbsp;");
        }

        public static readonly DependencyProperty SourceProperty = DependencyProperty.RegisterAttached(
        "Source",
        typeof(string),
        typeof(WebBrowserBehavior),
        new FrameworkPropertyMetadata(OnSourceChanged));

        [AttachedPropertyBrowsableForType(typeof(WebBrowser))]
        public static string GetSource(WebBrowser d) {
            return (string)d.GetValue(SourceProperty);
        }

        public static void SetSource(WebBrowser d, string value) {
            d.SetValue(SourceProperty, value);
        }

        private static void OnSourceChanged(DependencyObject dependencyObject, DependencyPropertyChangedEventArgs e) {
            WebBrowser webBrowser = dependencyObject as WebBrowser;
            if (webBrowser != null) {
                //Set Slient
                FieldInfo fiComWebBrowser = typeof(WebBrowser)
               .GetField("_axIWebBrowser2",
                    BindingFlags.Instance | BindingFlags.NonPublic);
                if (fiComWebBrowser == null) return;
                object objComWebBrowser = fiComWebBrowser.GetValue(webBrowser);

                if (objComWebBrowser != null) {
                    objComWebBrowser.GetType().InvokeMember(
                        "Silent", BindingFlags.SetProperty, null, objComWebBrowser,
                        new object[] { true });
                }

                if (e.NewValue == null) return;
                webBrowser.Source = new System.Uri(e.NewValue as string ?? "");
            }
        }
    }
}