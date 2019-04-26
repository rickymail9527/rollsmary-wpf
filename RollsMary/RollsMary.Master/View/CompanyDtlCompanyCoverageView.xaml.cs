using RollsMary.Base.View;
using System;
using System.Windows;
using System.Windows.Controls;

namespace RollsMary.Master.View {
    /// <summary>
    /// Description for CompanyDtl.
    /// </summary>
    public partial class CompanyDtlCompanyCoverageView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the CompanyDtl class.
        /// </summary>
        public CompanyDtlCompanyCoverageView() {
            this.DataContext = Master.ViewModel.ViewModelLocator.CompanyDtlCompanyCoverage(null);
            InitializeComponent();
        }

        public CompanyDtlCompanyCoverageView(string pKey = null) {
            this.DataContext = Master.ViewModel.ViewModelLocator.CompanyDtlCompanyCoverage(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CompanyDtlCompanyCoverage(null);
        }


        private void WebBrowser_LoadCompleted(object sender, System.Windows.Navigation.NavigationEventArgs e) {
            WebBrowser browser = sender as WebBrowser;
            ((ViewModel.CompanyDtlCompanyCoverageViewModel)browser.DataContext).WebBrowserLoadCompleted();

            //There are 2 limitation to show loading on WebBrowser
            // 1. The AdornerDecorator cannot be shown on the WebBrowser ( Can search 'adornerdecorator webbrowser' in google)
            // 2. Baidu map will show strangely after the WebBrowser size change.
            // I use a panel to show above the WebBrowser before WebBrowser complete. So that the loading will not be covered by the WebBrowser
            // After WebBrowser load complete, adjust the height of the panel to 0. Then, the WebBrowser will be shown.
            PanelForLoading.Height = 0;
        }
    }

    public static class WebBrowserUtility {
        public static readonly DependencyProperty BindableSourceProperty =
            DependencyProperty.RegisterAttached("BindableSource", typeof(string), typeof(WebBrowserUtility), new UIPropertyMetadata(null, BindableSourcePropertyChanged));

        public static string GetBindableSource(DependencyObject obj) {
            return (string)obj.GetValue(BindableSourceProperty);
        }

        public static void SetBindableSource(DependencyObject obj, string value) {
            obj.SetValue(BindableSourceProperty, value);
        }

        public static void BindableSourcePropertyChanged(DependencyObject o, DependencyPropertyChangedEventArgs e) {
            WebBrowser browser = o as WebBrowser;
            if (browser != null) {
                string uri = e.NewValue as string;
                browser.Source = !String.IsNullOrEmpty(uri) ? new Uri(uri) : null;

                browser.ObjectForScripting = ((ViewModel.CompanyDtlCompanyCoverageViewModel)browser.DataContext).objCallFromWebBroswer;
            }
        }

    }



}
