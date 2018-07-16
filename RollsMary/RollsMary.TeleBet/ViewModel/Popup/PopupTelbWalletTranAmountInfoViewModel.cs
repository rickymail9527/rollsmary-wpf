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
                    IsShowAmount = "N";
                    IsShowWinLossAmount = "Y";
                } else {
                    IsShowAmount = "Y";
                    IsShowWinLossAmount = "N";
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

        private string __IsShowAmount = "N";
        public string IsShowAmount { get { return __IsShowAmount; } set { Set(() => IsShowAmount, ref __IsShowAmount, value); } }

        private string __IsShowWinLossAmount = "N";
        public string IsShowWinLossAmount { get { return __IsShowWinLossAmount; } set { Set(() => IsShowWinLossAmount, ref __IsShowWinLossAmount, value); } }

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
                    UcPagerVM.RecordCount = RecordCount = _rp.wLst.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                } else {
                    if (TelebetCustomerIDAmountInfoLst != null) {
                        TelebetCustomerIDAmountInfoLst.Clear();
                    }
                    UcPagerVM.RecordCount = RecordCount = 0;
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } finally {
                IsBusy = false;
            }
        }

    }
}
