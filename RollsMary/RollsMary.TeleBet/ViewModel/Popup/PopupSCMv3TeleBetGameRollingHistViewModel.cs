using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using RollsMary.TeleBet.Service;
using RollsMary.TeleBet.TelebetService;
using System.Collections.ObjectModel;
using System.Linq;

namespace RollsMary.TeleBet.ViewModel.Popup {
    public class PopupSCMv3TeleBetGameRollingHistViewModel : ViewModelBase {
        public override void Cleanup() {
            if (UcPagerVM != null) {
                UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                UcPagerVM.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupSCMv3TeleBetGameRollingHistViewModel>(TypeKey);
        }

        private TelebetRepository __repository = new TelebetRepository();

        public PopupSCMv3TeleBetGameRollingHistViewModel() {

        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.POPUPSCMV3TELEBETGAMEROLLINGHIST;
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

        private ObservableCollection<GetTeleBetGameRollingHistByAdmissionIDResult> __telebetGameRollingHistLst;
        public ObservableCollection<GetTeleBetGameRollingHistByAdmissionIDResult> TelebetGameRollingHistLst { get { return __telebetGameRollingHistLst; } set { Set(() => TelebetGameRollingHistLst, ref __telebetGameRollingHistLst, value); } }

        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    LoadTelebetGameRollingHistLst();
                    break;
            }
        }

        private async void LoadTelebetGameRollingHistLst() {
            IsBusy = true;
            try {

                GetTeleBetGameRollingHistByAdmissionIDRt _rt = new GetTeleBetGameRollingHistByAdmissionIDRt() {
                    pAdmissionID = ParamIn.bData is long ? (long)ParamIn.bData : 0,
                    bPageNum = UcPagerVM.PageNum,
                    bPageSize = UcPagerVM.PageSize
                };

                GetTeleBetGameRollingHistByAdmissionIDRp _rp = await __repository.GetTeleBetGameRollingHistByAdmissionIDAsync(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wLst != null && _rp.wLst.Count() > 0) {
                        TelebetGameRollingHistLst = new ObservableCollection<GetTeleBetGameRollingHistByAdmissionIDResult>(_rp.wLst);
                        _UcPagerVM.RecordCount = RecordCount = TelebetGameRollingHistLst.Select(s => s.RecordCount).FirstOrDefault() ?? 0;
                    } else {
                        if (TelebetGameRollingHistLst != null) {
                            TelebetGameRollingHistLst.Clear();
                        }
                        _UcPagerVM.RecordCount = RecordCount = 0;
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } finally {
                IsBusy = false;
            }
        }
    }
}
