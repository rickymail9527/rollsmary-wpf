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
                
                browser.ObjectForScripting = ((ViewModel.CompanyDtlCompanyCoverageViewModel) browser.DataContext).objCallFromWebBroswer;
            }
        }

    }

    

}
