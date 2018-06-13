using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using RollsMary.TeleBet.Service;
using RollsMary.TeleBet.TelebetService;
using System.Collections.ObjectModel;
using System.Linq;

namespace RollsMary.TeleBet.ViewModel.Popup {
    public class PopupEasyBetGameRollingHistViewModel : ViewModelBase {

        public override void Cleanup() {
            if (UcPagerVM != null) {
                UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                UcPagerVM.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupEasybetGameHistViewModel>(TypeKey);
        }

        private TelebetRepository __repository = new TelebetRepository();

        public PopupEasyBetGameRollingHistViewModel() {

        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.POPUPEASYBETGAMEROLLINGHIST;
            ModuleTitle = Lang.global_txtRollTran;
            TitleName = Lang.global_txtRollTran;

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

        private ObservableCollection<GetEasyBetGameRollingHistBySessionIDResult> __easyBetGameRollingHistLst;
        public ObservableCollection<GetEasyBetGameRollingHistBySessionIDResult> EasybetGameRollingHistLst { get { return __easyBetGameRollingHistLst; } set { Set(() => EasybetGameRollingHistLst, ref __easyBetGameRollingHistLst, value); } }

        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    LoadEasybetGameRollingHistLst();
                    break;
            }
        }

        private async void LoadEasybetGameRollingHistLst() {
            IsBusy = true;
            try {

                GetEasyBetGameRollingHistBySessionIDRt _rt = new GetEasyBetGameRollingHistBySessionIDRt() {
                    pSessionID = (long)ParamIn.bData,
                    bPageNum = UcPagerVM.PageNum,
                    bPageSize = UcPagerVM.PageSize
                };

                GetEasyBetGameRollingHistBySessionIDRp _rp = await __repository.GetEasyBetGameRollingHistBySessionIDAsync(_rt);
                if (_rp.msg == "OK" && _rp.wLst.Count() > 0) {
                    EasybetGameRollingHistLst = new ObservableCollection<GetEasyBetGameRollingHistBySessionIDResult>(_rp.wLst);
                    _UcPagerVM.RecordCount = RecordCount = (int)EasybetGameRollingHistLst.FirstOrDefault().wRecordCount;
                } else {
                    if (EasybetGameRollingHistLst != null) {
                        EasybetGameRollingHistLst.Clear();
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

