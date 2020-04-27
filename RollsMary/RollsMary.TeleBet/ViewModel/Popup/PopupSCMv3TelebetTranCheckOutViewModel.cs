using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using RollsMary.TeleBet.Service;
using RollsMary.TeleBet.TelebetService;
using System.Collections.ObjectModel;
using System.Linq;

namespace RollsMary.TeleBet.ViewModel.Popup {
    public class PopupSCMv3TelebetTranCheckOutViewModel : ViewModelBase {
        public override void Cleanup() {
            if (UcPagerVM != null) {
                UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                UcPagerVM.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupSCMv3TelebetTranCheckOutViewModel>(TypeKey);
        }

        private TelebetRepository __repository = new TelebetRepository();

        public PopupSCMv3TelebetTranCheckOutViewModel() {

        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.POPUPSCMV3TELEBETTRANCHECKOUT;
            ModuleTitle = Lang.wWinLossAmt;
            TitleName = Lang.wWinLossAmt;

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

        private ObservableCollection<GetTelebetTranCheckOutByAdmissionIDResult> __teleBetTranCheckOutLst;
        public ObservableCollection<GetTelebetTranCheckOutByAdmissionIDResult> TeleBetTranCheckOutLst { get { return __teleBetTranCheckOutLst; } set { Set(() => TeleBetTranCheckOutLst, ref __teleBetTranCheckOutLst, value); } }

        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    LoadTelebetTranCheckOutLst();
                    break;
            }
        }

        private async void LoadTelebetTranCheckOutLst() {
            IsBusy = true;
            try {

                GetTelebetTranCheckOutByAdmissionIDRt _rt = new GetTelebetTranCheckOutByAdmissionIDRt() {
                    pAdmissionID = ParamIn.bData is long ? (long)ParamIn.bData : 0,
                    bPageNum = UcPagerVM.PageNum,
                    bPageSize = UcPagerVM.PageSize
                };

                GetTelebetTranCheckOutByAdmissionIDRp _rp = await __repository.GetTelebetTranCheckOutByAdmissionIDAsync(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wLst != null && _rp.wLst.Count() > 0) {
                        TeleBetTranCheckOutLst = new ObservableCollection<GetTelebetTranCheckOutByAdmissionIDResult>(_rp.wLst);
                        _UcPagerVM.RecordCount = RecordCount = TeleBetTranCheckOutLst.Select(s => s.RecordCount).FirstOrDefault() ?? 0;
                    } else {
                        if (TeleBetTranCheckOutLst != null) {
                            TeleBetTranCheckOutLst.Clear();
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
