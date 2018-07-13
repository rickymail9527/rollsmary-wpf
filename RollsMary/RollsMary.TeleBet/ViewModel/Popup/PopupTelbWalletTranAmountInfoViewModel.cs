using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using RollsMary.TeleBet.Service;
using RollsMary.TeleBet.TelebetService;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;

namespace RollsMary.TeleBet.ViewModel.Popup {
    public class PopupTelbWalletTranAmountInfoViewModel : ViewModelBase {

        public override void Cleanup() {
            if (UcPagerVM != null) {
                UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                UcPagerVM.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupTelbWalletTranAmountInfoViewModel>(TypeKey);
        }

        private TelebetRepository __repository = new TelebetRepository();

        public PopupTelbWalletTranAmountInfoViewModel() {

        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.POPUPTELBWALLETTRANAMOUNTINFO;
            //ModuleTitle = Lang.wAmountPoint;
            //TitleName = Lang.wAmountPoint;

            base.Set_ViewModel();
        }

        public override void Preload() {
            if (ParamIn != null) {
                if(ParamIn.bType == "wWinLossAmount") {
                    VisAmount = Visibility.Collapsed;
                    VisWinLossAmount = Visibility.Visible;
                } else {
                    VisWinLossAmount = Visibility.Collapsed;
                    VisAmount = Visibility.Visible;
                }
                UcPagerVM.PageNum = 1;
            }

            base.Preload();
        }

        private int __RecordCount = 0;
        public int RecordCount { get { return __RecordCount; } set { Set(() => RecordCount, ref __RecordCount, value); } }

        private UcPagerViewModel _UcPagerVM;

        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }

        private ObservableCollection<GetTelebetCustomerIDAmountInfoResult> __TelebetCustomerIDAmountInfoLst;
        public ObservableCollection<GetTelebetCustomerIDAmountInfoResult> TelebetCustomerIDAmountInfoLst { get { return __TelebetCustomerIDAmountInfoLst; } set { Set(() => TelebetCustomerIDAmountInfoLst, ref __TelebetCustomerIDAmountInfoLst, value); } }

        private Visibility __VisAmount;
        public Visibility VisAmount { get { return __VisAmount; } set { Set(() => VisAmount, ref __VisAmount, value); } }

        private Visibility __VisWinLossAmount;
        public Visibility VisWinLossAmount { get { return __VisWinLossAmount; } set { Set(() => VisWinLossAmount, ref __VisWinLossAmount, value); } }

        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    LoadData();
                    break;
            }
        }

        private async void LoadData() {
            IsBusy = true;
            try {

                GetTelebetCustomerIDAmountInfoRt _rt = new GetTelebetCustomerIDAmountInfoRt() {
                    pAgentCodeIn = ((GetTelebetCustomerIDAmountInfoRt)ParamIn.bData).pAgentCodeIn,
                    pCurrCode = ((GetTelebetCustomerIDAmountInfoRt)ParamIn.bData).pCurrCode,
                    pRatio = ((GetTelebetCustomerIDAmountInfoRt)ParamIn.bData).pRatio,
                    bPageNum = UcPagerVM.PageNum,
                    bPageSize = UcPagerVM.PageSize
                };

                GetTelebetCustomerIDAmountInfoRp _rp = await __repository.GetTelebetCustomerIDAmountInfoAsync(_rt);
                if (_rp.msg == "OK" && _rp.wLst.Count() > 0) {
                    TelebetCustomerIDAmountInfoLst = new ObservableCollection<GetTelebetCustomerIDAmountInfoResult>(_rp.wLst);
                    _UcPagerVM.RecordCount = RecordCount = TelebetCustomerIDAmountInfoLst.Count();
                } else {
                    if (TelebetCustomerIDAmountInfoLst != null) {
                        TelebetCustomerIDAmountInfoLst.Clear();
                    }
                    _UcPagerVM.RecordCount = RecordCount = 0;
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } finally {
                IsBusy = false;
            }
        }

    }
}
