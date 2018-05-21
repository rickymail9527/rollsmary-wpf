using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using RollsMary.TeleBet.Service;
using RollsMary.TeleBet.TelebetService;
using System.Collections.ObjectModel;
using System.Linq;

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

        private ObservableCollection<GetEasyBetGameHistBySessionIDResult> __easyBetGameHistLst;
        public ObservableCollection<GetEasyBetGameHistBySessionIDResult> EasyBetGameHistLst { get { return __easyBetGameHistLst; } set { Set(() => EasyBetGameHistLst, ref __easyBetGameHistLst, value); } }

        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    LoadEasybetGameHistLst();
                    break;
            }
        }

        private async void LoadEasybetGameHistLst() {
            IsBusy = true;
            try {

                GetEasyBetGameHistBySessionIDRt _rt = new GetEasyBetGameHistBySessionIDRt() {
                    pSessionID = (long)ParamIn.bData,
                    bPageNum = UcPagerVM.PageNum,
                    bPageSize = UcPagerVM.PageSize
                };

                GetEasyBetGameHistBySessionIDRp _rp = await __repository.GetEasyBetGameHistBySessionIDAsync(_rt);
                if (_rp.msg == "OK" && _rp.wLst.Count() > 0) {
                    EasyBetGameHistLst = new ObservableCollection<GetEasyBetGameHistBySessionIDResult>(_rp.wLst);
                    _UcPagerVM.RecordCount = RecordCount = (int)EasyBetGameHistLst.FirstOrDefault().wRecordCount;
                } else {
                    if (EasyBetGameHistLst != null) {
                        EasyBetGameHistLst.Clear();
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
