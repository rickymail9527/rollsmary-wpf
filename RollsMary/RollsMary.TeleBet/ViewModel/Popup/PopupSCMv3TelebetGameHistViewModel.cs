using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using RollsMary.TeleBet.Service;
using RollsMary.TeleBet.TelebetService;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Controls;
namespace RollsMary.TeleBet.ViewModel.Popup {
    public class PopupSCMv3TelebetGameHistViewModel : ViewModelBase {
        public override void Cleanup() {
            if (UcPagerVM != null) {
                UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                UcPagerVM.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupSCMv3TelebetGameHistViewModel>(TypeKey);
        }
        //2019-04-28 添加匯出/全部匯出數據
        private RelayCommand<object> __exportCommand;
        public RelayCommand<object> ExportCommand {
            get {
                if (__exportCommand == null) {
                    __exportCommand = new RelayCommand<object>((pListView) => OnExportCommand(pListView));
                }
                return __exportCommand;
            }
        }

        private RelayCommand<object> __exportAllCommand;
        public RelayCommand<object> ExportAllCommand {
            get {
                if (__exportAllCommand == null) {
                    __exportAllCommand = new RelayCommand<object>((pListView) => OnExportAllCommand(pListView));
                }
                return __exportAllCommand;
            }
        }


        private async void ExportAll(ListView pListView) {
            IsBusy = true;
            try {
                //2019-04-28 電投記錄V3 點數, 匯出所有
                GetTelebetGameHistByAdmissionIDRp _u;
                GetTelebetGameHistByAdmissionIDRt _rt = new GetTelebetGameHistByAdmissionIDRt() {
                    pAdmissionID = ParamIn.bData is long ? (long)ParamIn.bData : 0,
                    bPageNum = 1,
                    bPageSize = 99999999
                };
                _u = await __repository.GetTelebetGameHistByAdmissionIDAsync(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        Share.Helper.Report.ExportToExcel.ExportFromListView<GetTelebetGameHistByAdmissionIDResult>(pListView as ListView, _u.wLst);
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy = false;
            }
        }


        private void OnExportCommand(object pListView) {
            if (pListView is ListView) {
                Share.Helper.Report.ExportToExcel.ExportFromListView<GetTelebetGameHistByAdmissionIDResult>(pListView as ListView);
            }
        }

        private void OnExportAllCommand(object pListView) {
            if (pListView is ListView) {
                ExportAll(pListView as ListView);
            }
        }

        //2019-04-28 添加匯出/全部匯出數據 END


        private TelebetRepository __repository = new TelebetRepository();

        public PopupSCMv3TelebetGameHistViewModel() {

        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.POPUPSCMV3TELEBETGAMEHIST;
            ModuleTitle = Lang.wAmountPoint;
            TitleName = Lang.wAmountPoint;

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

        private ObservableCollection<GetTelebetGameHistByAdmissionIDResult> __teleBetBetGameHistLst;
        public ObservableCollection<GetTelebetGameHistByAdmissionIDResult> TeleBetGameHistLst { get { return __teleBetBetGameHistLst; } set { Set(() => TeleBetGameHistLst, ref __teleBetBetGameHistLst, value); } }

        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    LoadTelebetGameHistLst();
                    break;
            }
        }

        private async void LoadTelebetGameHistLst() {
            IsBusy = true;
            try {

                GetTelebetGameHistByAdmissionIDRt _rt = new GetTelebetGameHistByAdmissionIDRt() {
                    pAdmissionID = ParamIn.bData is long ? (long)ParamIn.bData : 0,
                    bPageNum = UcPagerVM.PageNum,
                    bPageSize = UcPagerVM.PageSize
                };

                GetTelebetGameHistByAdmissionIDRp _rp = await __repository.GetTelebetGameHistByAdmissionIDAsync(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wLst != null && _rp.wLst.Count() > 0) {
                        TeleBetGameHistLst = new ObservableCollection<GetTelebetGameHistByAdmissionIDResult>(_rp.wLst);
                        _UcPagerVM.RecordCount = RecordCount = TeleBetGameHistLst.Select(s => s.RecordCount).FirstOrDefault() ?? 0;
                    } else {
                        if (TeleBetGameHistLst != null) {
                            TeleBetGameHistLst.Clear();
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
