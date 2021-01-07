using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using RollsMary.TeleBet.Service;
using RollsMary.TeleBet.TelebetService;
using System.Collections.ObjectModel;
using System.Linq;


namespace RollsMary.TeleBet.ViewModel.Popup {
    public class PopupSCMv3TelbWalletTranViewModel : ViewModelBase {
        public override void Cleanup() {
            if (UcPagerVM != null) {
                UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                UcPagerVM.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupSCMv3TelbWalletTranViewModel>(TypeKey);
        }

        private TelebetRepository __repository = new TelebetRepository();

        public PopupSCMv3TelbWalletTranViewModel() {

        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.POPUPSCMV3TELBWALLETTRAN;
            //ModuleTitle = Lang.wAmountPoint;
            //TitleName = Lang.wAmountPoint;

            base.Set_ViewModel();
        }

        public override void Preload() {
            if (ParamIn != null) {
                if (ParamIn.bType == "wWinLossAmount") {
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

        private ObservableCollection<GetTelebetWalletTranAmountInfoResult> __TelebetWalletTranAmountInfoLst;
        public ObservableCollection<GetTelebetWalletTranAmountInfoResult> TelebetWalletTranAmountInfoLst { get { return __TelebetWalletTranAmountInfoLst; } set { Set(() => TelebetWalletTranAmountInfoLst, ref __TelebetWalletTranAmountInfoLst, value); } }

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
                string _agentCodeIn = string.Empty;
                string _currCode = string.Empty;
                decimal? _ratio = null;

                if (ParamIn != null && ParamIn.bData is GetTelebetWalletTranAmountInfoRt) {
                    GetTelebetWalletTranAmountInfoRt _paramData = ParamIn.bData as GetTelebetWalletTranAmountInfoRt;
                    _agentCodeIn = _paramData.pAgentCodeIn;
                    _currCode = _paramData.pCurrCode;
                    _ratio = _paramData.pRatio;
                }

                GetTelebetWalletTranAmountInfoRt _rt = new GetTelebetWalletTranAmountInfoRt() {
                    pAgentCodeIn = _agentCodeIn,
                    pCurrCode = _currCode,
                    pRatio = _ratio,
                    bPageNum = UcPagerVM.PageNum,
                    bPageSize = UcPagerVM.PageSize
                };

                GetTelebetWalletTranAmountInfoRp _rp = await __repository.GetTelebetWalletTranAmountInfoAsync(_rt);
                if (_rp.msg == "OK" && _rp.wLst.Count() > 0) {
                    TelebetWalletTranAmountInfoLst = new ObservableCollection<GetTelebetWalletTranAmountInfoResult>(_rp.wLst);
                    UcPagerVM.RecordCount = RecordCount = _rp.wLst.Select(s => s.RecordCount).FirstOrDefault() ?? 0;
                } else {
                    if (TelebetWalletTranAmountInfoLst != null) {
                        TelebetWalletTranAmountInfoLst.Clear();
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
