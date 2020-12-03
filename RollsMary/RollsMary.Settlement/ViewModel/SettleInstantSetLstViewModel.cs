using RollsMary.Settlement.Service;
using RollsMary.Settlement.SettlementService;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;

namespace RollsMary.Settlement.ViewModel {
    public class SettleInstantSetLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<SettleInstantSetLstViewModel>(TypeKey);
        }

        #region private properties
        private ISettlementRepository _repository;
        #endregion

        #region Constructor
        public SettleInstantSetLstViewModel(ISettlementRepository repository) {
            _repository = repository;
        }
        #endregion

        #region public function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.SETTLEINSTANTSETLST;
            //@@ModuleTitle = Lang.typeSETTLEINSTANTSETLST_Core;
            TitleName = Lang.typeSETTLEINSTANTSETLST_Core;
            base.Set_ViewModel();
        }
        public override void Preload() {

            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        public override bool Before_SearchCommand() {
            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            LoadData();
        }

        public override void Run_SaveCommand() {
            base.Run_SaveCommand();
            SaveData();
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetSettleInstantSetResult>(pListView);
        //}

        #endregion

        #region Data binding
        private bool __isBusy1;
        public bool IsBusy1 { get { return __isBusy1; } set { Set(() => IsBusy1, ref __isBusy1, value); } }

        private bool __isBusy2;
        public bool IsBusy2 { get { return __isBusy2; } set { Set(() => IsBusy2, ref __isBusy2, value); } }

        private bool __isBusy3;
        public bool IsBusy3 { get { return __isBusy3; } set { Set(() => IsBusy3, ref __isBusy3, value); } }

        private bool __isBusy4;
        public bool IsBusy4 { get { return __isBusy4; } set { Set(() => IsBusy4, ref __isBusy4, value); } }

        private bool __isBusy5;
        public bool IsBusy5 { get { return __isBusy5; } set { Set(() => IsBusy5, ref __isBusy5, value); } }

        private bool __isBusy6;
        public bool IsBusy6 { get { return __isBusy6; } set { Set(() => IsBusy6, ref __isBusy6, value); } }

        private bool __isBusy7;
        public bool IsBusy7 { get { return __isBusy7; } set { Set(() => IsBusy7, ref __isBusy7, value); } }

        private bool __isBusy8;
        public bool IsBusy8 { get { return __isBusy8; } set { Set(() => IsBusy8, ref __isBusy8, value); } }

        private bool __isBusy9;
        public bool IsBusy9 { get { return __isBusy9; } set { Set(() => IsBusy9, ref __isBusy9, value); } }

        private bool __isBusy10;
        public bool IsBusy10 { get { return __isBusy10; } set { Set(() => IsBusy10, ref __isBusy10, value); } }

        private bool __isBusy11;
        public bool IsBusy11 { get { return __isBusy11; } set { Set(() => IsBusy11, ref __isBusy11, value); } }

        private bool __isBusy12;
        public bool IsBusy12 { get { return __isBusy12; } set { Set(() => IsBusy12, ref __isBusy12, value); } }

        private bool __isBusy13;
        public bool IsBusy13 { get { return __isBusy13; } set { Set(() => IsBusy13, ref __isBusy13, value); } }

        private bool __isBusy14;
        public bool IsBusy14 { get { return __isBusy14; } set { Set(() => IsBusy14, ref __isBusy14, value); } }

        private ObservableCollection<GetSettleInstantSetResult> __SettleInstantSetI_Sys = new ObservableCollection<GetSettleInstantSetResult>();
        public ObservableCollection<GetSettleInstantSetResult> SettleInstantSetI_Sys { get { return __SettleInstantSetI_Sys; } set { Set(() => SettleInstantSetI_Sys, ref __SettleInstantSetI_Sys, value); } }

        private ObservableCollection<GetSettleInstantSetResult> __SettleInstantSetI_D = new ObservableCollection<GetSettleInstantSetResult>();
        public ObservableCollection<GetSettleInstantSetResult> SettleInstantSetI_D { get { return __SettleInstantSetI_D; } set { Set(() => SettleInstantSetI_D, ref __SettleInstantSetI_D, value); } }

        private ObservableCollection<GetSettleInstantSetResult> __SettleInstantSetI_I = new ObservableCollection<GetSettleInstantSetResult>();
        public ObservableCollection<GetSettleInstantSetResult> SettleInstantSetI_I { get { return __SettleInstantSetI_I; } set { Set(() => SettleInstantSetI_I, ref __SettleInstantSetI_I, value); } }

        private ObservableCollection<GetSettleInstantSetResult> __SettleInstantSetMI_Sys = new ObservableCollection<GetSettleInstantSetResult>();
        public ObservableCollection<GetSettleInstantSetResult> SettleInstantSetMI_Sys { get { return __SettleInstantSetMI_Sys; } set { Set(() => SettleInstantSetMI_Sys, ref __SettleInstantSetMI_Sys, value); } }

        private ObservableCollection<GetSettleInstantSetResult> __SettleInstantSetMI_D = new ObservableCollection<GetSettleInstantSetResult>();
        public ObservableCollection<GetSettleInstantSetResult> SettleInstantSetMI_D { get { return __SettleInstantSetMI_D; } set { Set(() => SettleInstantSetMI_D, ref __SettleInstantSetMI_D, value); } }

        private ObservableCollection<GetSettleInstantSetResult> __SettleInstantSetMI_I = new ObservableCollection<GetSettleInstantSetResult>();
        public ObservableCollection<GetSettleInstantSetResult> SettleInstantSetMI_I { get { return __SettleInstantSetMI_I; } set { Set(() => SettleInstantSetMI_I, ref __SettleInstantSetMI_I, value); } }

        private ObservableCollection<GetSettleInstantSetResult> __SettleInstantSetC_Sys = new ObservableCollection<GetSettleInstantSetResult>();
        public ObservableCollection<GetSettleInstantSetResult> SettleInstantSetC_Sys { get { return __SettleInstantSetC_Sys; } set { Set(() => SettleInstantSetC_Sys, ref __SettleInstantSetC_Sys, value); } }

        private ObservableCollection<GetSettleInstantSetResult> __SettleInstantSetC_D = new ObservableCollection<GetSettleInstantSetResult>();
        public ObservableCollection<GetSettleInstantSetResult> SettleInstantSetC_D { get { return __SettleInstantSetC_D; } set { Set(() => SettleInstantSetC_D, ref __SettleInstantSetC_D, value); } }

        private ObservableCollection<GetSettleInstantSetResult> __SettleInstantSetManila_Sys = new ObservableCollection<GetSettleInstantSetResult>();
        public ObservableCollection<GetSettleInstantSetResult> SettleInstantSetManila_Sys { get { return __SettleInstantSetManila_Sys; } set { Set(() => SettleInstantSetManila_Sys, ref __SettleInstantSetManila_Sys, value); } }

        private ObservableCollection<GetSettleInstantSetResult> __SettleInstantSetManila_I = new ObservableCollection<GetSettleInstantSetResult>();
        public ObservableCollection<GetSettleInstantSetResult> SettleInstantSetManila_I { get { return __SettleInstantSetManila_I; } set { Set(() => SettleInstantSetManila_I, ref __SettleInstantSetManila_I, value); } }

        private ObservableCollection<GetSettleInstantSetResult> __SettleInstantSetVietnam_Sys = new ObservableCollection<GetSettleInstantSetResult>();
        public ObservableCollection<GetSettleInstantSetResult> SettleInstantSetVietnam_Sys { get { return __SettleInstantSetVietnam_Sys; } set { Set(() => SettleInstantSetVietnam_Sys, ref __SettleInstantSetVietnam_Sys, value); } }

        private ObservableCollection<GetSettleInstantSetResult> __SettleInstantSetVietnam_I = new ObservableCollection<GetSettleInstantSetResult>();
        public ObservableCollection<GetSettleInstantSetResult> SettleInstantSetVietnam_I { get { return __SettleInstantSetVietnam_I; } set { Set(() => SettleInstantSetVietnam_I, ref __SettleInstantSetVietnam_I, value); } }


        private ObservableCollection<GetSettleInstantSetResult> __SettleInstantSetCambodia_Sys = new ObservableCollection<GetSettleInstantSetResult>();
        public ObservableCollection<GetSettleInstantSetResult> SettleInstantSetCambodia_Sys { get { return __SettleInstantSetCambodia_Sys; } set { Set(() => SettleInstantSetCambodia_Sys, ref __SettleInstantSetCambodia_Sys, value); } }

        private ObservableCollection<GetSettleInstantSetResult> __SettleInstantSetCambodia_I = new ObservableCollection<GetSettleInstantSetResult>();
        public ObservableCollection<GetSettleInstantSetResult> SettleInstantSetCambodia_I { get { return __SettleInstantSetCambodia_I; } set { Set(() => SettleInstantSetCambodia_I, ref __SettleInstantSetCambodia_I, value); } }

        #endregion

        #region private functions
        private async void LoadSettleInstantSetI_Sys() {
            try {
                IsBusy1 = true;
                var _u = await _repository.GetSettleInstantSet("I", "SYS");
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        SettleInstantSetI_Sys = new ObservableCollection<GetSettleInstantSetResult>(_u.wLst);
                    } else {
                        if (SettleInstantSetI_Sys != null) {
                            SettleInstantSetI_Sys.Clear();
                        }
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy1 = false;
            }
        }

        private async void LoadSettleInstantSetI_D() {
            try {
                IsBusy5 = true;
                var _u = await _repository.GetSettleInstantSet("I", "D");
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        SettleInstantSetI_D = new ObservableCollection<GetSettleInstantSetResult>(_u.wLst);
                    } else {
                        if (SettleInstantSetI_D != null) {
                            SettleInstantSetI_D.Clear();
                        }
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy5 = false;
            }
        }

        private async void LoadSettleInstantSetI_I() {
            try {
                IsBusy9 = true;
                var _u = await _repository.GetSettleInstantSet("I", "I");
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        SettleInstantSetI_I = new ObservableCollection<GetSettleInstantSetResult>(_u.wLst);
                    } else {
                        if (SettleInstantSetI_I != null) {
                            SettleInstantSetI_I.Clear();
                        }
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy9 = false;
            }
        }

        private async void LoadSettleInstantSetMI_Sys() {
            try {
                IsBusy2 = true;
                var _u = await _repository.GetSettleInstantSet("MI", "SYS");
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        SettleInstantSetMI_Sys = new ObservableCollection<GetSettleInstantSetResult>(_u.wLst);
                    } else {
                        if (SettleInstantSetMI_Sys != null) {
                            SettleInstantSetMI_Sys.Clear();
                        }
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy2 = false;
            }
        }

        private async void LoadSettleInstantSetMI_D() {
            try {
                IsBusy6 = true;
                var _u = await _repository.GetSettleInstantSet("MI", "D");
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        SettleInstantSetMI_D = new ObservableCollection<GetSettleInstantSetResult>(_u.wLst);
                    } else {
                        if (SettleInstantSetMI_D != null) {
                            SettleInstantSetMI_D.Clear();
                        }
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy6 = false;
            }
        }

        private async void LoadSettleInstantSetMI_I() {
            try {
                IsBusy10 = true;
                var _u = await _repository.GetSettleInstantSet("MI", "I");
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        SettleInstantSetMI_I = new ObservableCollection<GetSettleInstantSetResult>(_u.wLst);
                    } else {
                        if (SettleInstantSetMI_I != null) {
                            SettleInstantSetMI_I.Clear();
                        }
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy10 = false;
            }
        }

        private async void LoadSettleInstantSetC_Sys() {
            try {
                IsBusy3 = true;
                var _u = await _repository.GetSettleInstantSet("C", "SYS");
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        SettleInstantSetC_Sys = new ObservableCollection<GetSettleInstantSetResult>(_u.wLst);
                    } else {
                        if (SettleInstantSetC_Sys != null) {
                            SettleInstantSetC_Sys.Clear();
                        }
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy3 = false;
            }
        }

        private async void LoadSettleInstantSetC_D() {
            try {
                IsBusy7 = true;
                var _u = await _repository.GetSettleInstantSet("C", "D");
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        SettleInstantSetC_D = new ObservableCollection<GetSettleInstantSetResult>(_u.wLst);
                    } else {
                        if (SettleInstantSetC_D != null) {
                            SettleInstantSetC_D.Clear();
                        }
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy7 = false;
            }
        }

        private async void LoadSettleInstantSetManila_Sys() {
            try {
                IsBusy4 = true;
                var _u = await _repository.GetSettleInstantSet("MA", "SYS");
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        SettleInstantSetManila_Sys = new ObservableCollection<GetSettleInstantSetResult>(_u.wLst);
                    } else {
                        if (SettleInstantSetManila_Sys != null) {
                            SettleInstantSetManila_Sys.Clear();
                        }
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy4 = false;
            }
        }

        private async void LoadSettleInstantSetManila_I() {
            try {
                IsBusy8 = true;
                var _u = await _repository.GetSettleInstantSet("MA", "I");
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        SettleInstantSetManila_I = new ObservableCollection<GetSettleInstantSetResult>(_u.wLst);
                    } else {
                        if (SettleInstantSetManila_I != null) {
                            SettleInstantSetManila_I.Clear();
                        }
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy8 = false;
            }
        }

        private async void LoadSettleInstantSetVietnam_Sys() {
            try {
                IsBusy11 = true;
                var _u = await _repository.GetSettleInstantSet("VN", "SYS");
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        SettleInstantSetVietnam_Sys = new ObservableCollection<GetSettleInstantSetResult>(_u.wLst);
                    } else {
                        if (SettleInstantSetVietnam_Sys != null) {
                            SettleInstantSetVietnam_Sys.Clear();
                        }
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy11 = false;
            }
        }

        private async void LoadSettleInstantSetVietnam_I() {
            try {
                IsBusy12 = true;
                var _u = await _repository.GetSettleInstantSet("VN", "I");
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        SettleInstantSetVietnam_I = new ObservableCollection<GetSettleInstantSetResult>(_u.wLst);
                    } else {
                        if (SettleInstantSetVietnam_I != null) {
                            SettleInstantSetVietnam_I.Clear();
                        }
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy12 = false;
            }
        }

        private async void LoadSettleInstantSetCambodia_Sys() {
            try {
                IsBusy13 = true;
                var _u = await _repository.GetSettleInstantSet("CB", "SYS");
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        SettleInstantSetCambodia_Sys = new ObservableCollection<GetSettleInstantSetResult>(_u.wLst);
                    } else {
                        if (SettleInstantSetCambodia_Sys != null) {
                            SettleInstantSetCambodia_Sys.Clear();
                        }
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy13 = false;
            }
        }

        private async void LoadSettleInstantSetCambodia_I() {
            try {
                IsBusy14 = true;
                var _u = await _repository.GetSettleInstantSet("CB", "I");
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        SettleInstantSetCambodia_I = new ObservableCollection<GetSettleInstantSetResult>(_u.wLst);
                    } else {
                        if (SettleInstantSetCambodia_I != null) {
                            SettleInstantSetCambodia_I.Clear();
                        }
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy14 = false;
            }
        }

        private void LoadData() {
            LoadSettleInstantSetC_D();
            LoadSettleInstantSetC_Sys();
            LoadSettleInstantSetI_D();
            LoadSettleInstantSetI_I();
            LoadSettleInstantSetI_Sys();
            LoadSettleInstantSetManila_I();
            LoadSettleInstantSetManila_Sys();
            LoadSettleInstantSetMI_D();
            LoadSettleInstantSetMI_I();
            LoadSettleInstantSetMI_Sys();
            LoadSettleInstantSetVietnam_I();
            LoadSettleInstantSetVietnam_Sys();
            LoadSettleInstantSetCambodia_I();
            LoadSettleInstantSetCambodia_Sys();
        }

        private async void SaveData() {
            try {
                IsBusy = true;
                var _list = new List<GetSettleInstantSetResult>();
                _list.AddRange(SettleInstantSetC_D);
                _list.AddRange(SettleInstantSetC_Sys);
                _list.AddRange(SettleInstantSetI_D);
                _list.AddRange(SettleInstantSetI_I);
                _list.AddRange(SettleInstantSetI_Sys);
                _list.AddRange(SettleInstantSetManila_I);
                _list.AddRange(SettleInstantSetManila_Sys);
                _list.AddRange(SettleInstantSetMI_D);
                _list.AddRange(SettleInstantSetMI_I);
                _list.AddRange(SettleInstantSetMI_Sys);
                _list.AddRange(SettleInstantSetVietnam_I);
                _list.AddRange(SettleInstantSetVietnam_Sys);
                _list.AddRange(SettleInstantSetCambodia_I);
                _list.AddRange(SettleInstantSetCambodia_Sys);
                foreach (var item in _list) {
                    item.wUpdBy = base.UpdateUserRid ?? 0;
                }
                var _rtn = await _repository.SetSettleInstantSet(_list);
                if (_rtn.msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    LoadData();
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
                }
            } finally {
                IsBusy = false;
            }
        }
        #endregion
    }
}
