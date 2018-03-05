using RollsMary.WebApi.OpAPIPage.Model;
using System.Collections.Generic;
using System.Windows;
using System.Windows.Media.Imaging;

namespace RollsMary.WebApi.OpAPIPage {
    /// <summary>
    /// Interaction logic for CustPageView.xaml
    /// </summary>
    public partial class CustPageView : Window {
        public CustPageView() {
            InitializeComponent();
        }

        public void InitCustData(string pCustName, List<OpApiCustListModel> pCustList, List<OpApiCustBetTranModel> pCustBetTranList, BitmapImage pCustPhoto, int pHeight) {
            lblCustName.Text = pCustName;
            itemLstCust.ItemsSource = pCustList;
            itemLstCustBetTran.ItemsSource = pCustBetTranList;
            cavMain.Height = pHeight;
            imgCust.Source = pCustPhoto;
        }

        public void SetValue(string pValue) {
            lblText.Text = pValue;
        }
    }
}
