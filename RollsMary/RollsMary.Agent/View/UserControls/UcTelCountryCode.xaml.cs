using RollsMary.Agent.AgentService;
using RollsMary.Base.View;
using System.Windows;
using System.Windows.Controls;

namespace RollsMary.Agent.View.UserControls {
    /// <summary>
    /// Interaction logic for UcTelCountryCode.xaml
    /// </summary>
    public partial class UcTelCountryCode : BaseCore {

        public UcTelCountryCode() {
            InitializeComponent();
            LayoutRoot.DataContext = this;
        }

        ////private ICommand _countryCodeSelected;
        //public ICommand CountryCodeSelected { get; set; }

        public bool AutoLoad { get; set; }

        public static readonly DependencyProperty SelectedCountryCodeProperty =
            DependencyProperty.Register("SelectedCountryCode", typeof(string), typeof(UcTelCountryCode));

        public string SelectedCountryCode {
            get {
                return (string)GetValue(SelectedCountryCodeProperty);
            }
            set {
                SetValue(SelectedCountryCodeProperty, value);
            }
        }

        public static readonly DependencyProperty SourceProperty =
            DependencyProperty.Register("Source", typeof(object), typeof(UcTelCountryCode));

        public object Source {
            get {
                return GetValue(SourceProperty);
            }
            set {
                SetValue(SourceProperty, value);
            }
        }

        private void btnChina_Click(object sender, RoutedEventArgs e) {
            SelectedCountryCode = "+86";
        }

        private void btnHongKong_Click(object sender, RoutedEventArgs e) {
            SelectedCountryCode = "+852";
        }

        private void btnMacau_Click(object sender, RoutedEventArgs e) {
            SelectedCountryCode = "+853";
        }

        private void cbOtherCountry_SelectionChanged(object sender, SelectionChangedEventArgs e) {
            //if (e.RemovedItems.Count > 0 && e.AddedItems.Count > 0) {
            //    SelectedCountryCode = "+" + ((GetCountryCodeResult)e.AddedItems[0]).wDialCode;
            //}
        }
    }
}
