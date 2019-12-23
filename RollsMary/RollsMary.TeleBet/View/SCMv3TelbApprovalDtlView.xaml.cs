using RollsMary.Base.View;
using RollsMary.Share.Global;
using System.Windows;
using System.Linq;

namespace RollsMary.TeleBet.View {
    /// <summary>
    /// Interaction logic for SCMv3TelbApprovalDtlView.xaml
    /// </summary>
    public partial class SCMv3TelbApprovalDtlView : BaseCore {
        public SCMv3TelbApprovalDtlView() {
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.SCMv3TelbApprovalDtl(null);
            InitializeComponent();
            ResetSize();
        }

        public SCMv3TelbApprovalDtlView(string pKey = null) {
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.SCMv3TelbApprovalDtl(pKey);
            InitializeComponent();
            ResetSize();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.SCMv3TelbApprovalDtl(null);

        }

        private void ResetSize() {

            //double _heigh = (this.ActualHeight <= 400) ? SystemParameters.PrimaryScreenHeight - 400 : this.ActualHeight - 100;
            //if (_heigh <= 400) {
            //    _heigh = 400;
            //}
            //if (SysInfo.GetLoginInfoSysParam("SCMV3_SHOW_EASYBET_COMPLST", "").Split(',').Contains(LoginInfo.wCompNo.ToString())) {//R#56462,OP#25694,好E投部分需要處理所有Request 都到菲律賓中央確認,所以暫時E城出碼部分只有菲律賓中央確認可以顯示
            //    // IsShowEasyBet = true;
            //    dpTelebet.Height = _heigh / 2;
            //    dpEasyBet.Height = _heigh / 2;
            //} else {
            //    dpTelebet.Height = _heigh;
            //}


        }

        private void BaseCore_SizeChanged(object sender, SizeChangedEventArgs e) {
            //ResetSize();
        }
    }
}
