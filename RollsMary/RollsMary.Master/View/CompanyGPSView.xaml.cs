using RollsMary.Base.View;
using System;
using System.Windows;
using System.Windows.Controls;

namespace RollsMary.Master.View {
    /// <summary>
    /// Description for CompanyGPS.
    /// </summary>
    public partial class CompanyGPSView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the CompanyGPS class.
        /// </summary>
        public CompanyGPSView() {
            this.DataContext = Master.ViewModel.ViewModelLocator.CompanyGPS(null);
            InitializeComponent();
        }

        public CompanyGPSView(string pKey = null) {
            this.DataContext = Master.ViewModel.ViewModelLocator.CompanyGPS(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CompanyGPS(null);
        }
        private void WebBrowser_LoadCompleted(object sender, System.Windows.Navigation.NavigationEventArgs e) {
            WebBrowser browser = sender as WebBrowser;
            ((ViewModel.CompanyGPSViewModel)browser.DataContext).WebBrowserLoadCompleted();

        }

    }

    public static class SCWebBrowserUtility {
        public static readonly DependencyProperty BindableSourceProperty =
            DependencyProperty.RegisterAttached("BindableSource", typeof(string), typeof(SCWebBrowserUtility), new UIPropertyMetadata(null, ServiceCounter_BindableSourcePropertyChanged));

        public static string GetBindableSource(DependencyObject obj) {
            return (string)obj.GetValue(BindableSourceProperty);
        }

        public static void SetBindableSource(DependencyObject obj, string value) {
            obj.SetValue(BindableSourceProperty, value);
        }

        public static void ServiceCounter_BindableSourcePropertyChanged(DependencyObject o, DependencyPropertyChangedEventArgs e) {
            WebBrowser browser = o as WebBrowser;
            if (browser != null) {
                string uri = e.NewValue as string;
                browser.Source = !String.IsNullOrEmpty(uri) ? new Uri(uri) : null;

                browser.ObjectForScripting = ((ViewModel.CompanyGPSViewModel)browser.DataContext).objCallFromWebBroswer;
            }
        }

    }

}