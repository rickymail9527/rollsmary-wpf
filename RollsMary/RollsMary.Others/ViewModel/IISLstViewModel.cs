using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Others.OthersService;
using RollsMary.Others.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Others.ViewModel {

    public class IISLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        private List<GetIISOfflineBatchLstResult> __GetIISOfflineBatchLstResult;
        private bool __isShowTab = false;
        private IOthersRepository __repository;
        private RelayCommand<object> __ShowSubCommand;
        private RelayCommand<object> __ShowTabCommand;
        private UcPagerViewModel __UcPagerVM;
        private GetIOUTranOALstResult __selectedIOUTranOAData;
        private bool __isShowSelectedIOUTranOA = false;

        public List<GetIISOfflineBatchLstResult> GetIISOfflineBatchLstResult {
            get {
                return __GetIISOfflineBatchLstResult;
            }
            set {
                Set(() => GetIISOfflineBatchLstResult, ref __GetIISOfflineBatchLstResult, value);
            }
        }

        public bool IsShowTab {
            get {
                return __isShowTab;
            }
            set { Set(() => IsShowTab, ref __isShowTab, value); }
        }

        public GetIOUTranOALstResult SelectedIOUTranOAData {
            get { return __selectedIOUTranOAData; }
            set {
                Set(() => SelectedIOUTranOAData, ref __selectedIOUTranOAData, value);
                RaisePropertyChanged("SelectedIOUTranOADataForDisplay");
                RaisePropertyChanged("IsShowSelectedIOUTranOA");
            }
        }

        public List<GetIOUTranOALstResult> SelectedIOUTranOADataForDisplay {
            get { return new List<GetIOUTranOALstResult>() { SelectedIOUTranOAData }; }
            set { }
        }

        public bool IsShowSelectedIOUTranOA {
            get { return SelectedIOUTranOAData != null && SelectedIOUTranOAData.wOfflineOAStatus == 'P'; }
            set { }
        }

        public RelayCommand<object> ShowSubCommand {
            get {
                if (__ShowSubCommand == null) {
                    __ShowSubCommand = new RelayCommand<object>((param) => OnShowSub(param));
                }
                return __ShowSubCommand;
            }
        }

        public RelayCommand<object> ShowTabCommand {
            get {
                if (__ShowTabCommand == null) {
                    __ShowTabCommand = new RelayCommand<object>((param) => OnShowTab(param));
                }
                return __ShowTabCommand;
            }
        }

        public UcPagerViewModel UcPagerVM {
            get {
                if (__UcPagerVM == null) {
                    __UcPagerVM = new UcPagerViewModel();
                    __UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }

                return __UcPagerVM;
            }
        }

        public IISLstViewModel(IOthersRepository repository) {
            __repository = repository;
        }

        private void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    LoadData();
                    break;
            }
        }

        private void GetIISOfflineBatchLst() {
            try {
                GetIISOfflineBatchLstRp _u = __repository.GetIISOfflineBatchLst();

                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetIISOfflineBatchLstResult = new List<GetIISOfflineBatchLstResult>(_u.wLst);
                    } else {
                        if (GetIISOfflineBatchLstResult != null)
                            GetIISOfflineBatchLstResult.Clear();
                        __UcPagerVM.RecordCount = 0;
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } catch (System.Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void GetIOUTranOALst() {
            if (GetIISOfflineBatchLstResult == null || GetIISOfflineBatchLstResult.Count() == 0)
                return;

            try {
                GetIISOfflineBatchLstResult.ForEach(q => {
                    GetIOUTranOALstRt _rt = new GetIOUTranOALstRt() {
                        pCompNo = q.wCompNo,
                        pLastOfflineDateTime = q.wOfflineDateTime
                    };

                    GetIOUTranOALstRp _u = __repository.GetIOUTranOALst(_rt);

                    if (_u.msg == "OK" && _u.wRecordCount > 0) {
                        q.IOUTranOALst = new List<GetIOUTranOALstResult>(_u.wLst);
                    }
                });
            } catch (System.Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void LoadData() {
            IsBusy = true;
            try {
                GetIISOfflineBatchLst();
                GetIOUTranOALst();
            } finally {
                IsBusy = false;
            }
        }

        private void OnShowSub(object pData) {
            if (((GetIISOfflineBatchLstResult)pData).OARecordCounter > 0) {
                ((GetIISOfflineBatchLstResult)pData).IsShowSub = !((GetIISOfflineBatchLstResult)pData).IsShowSub;
                SelectedIOUTranOAData = null;
            }
        }

        private void OnShowTab(object pData) {
            IsShowTab = !IsShowTab;
            GetIISOfflineBatchLstResult.Select(q => {
                if (q.OARecordCounter > 0)
                    q.IsShowSub = !q.IsShowSub;
                return q;
            }).ToList();
            SelectedIOUTranOAData = null;
        }

        public override bool Before_SearchCommand() {
            return base.Before_SearchCommand();
        }

        public override void Cleanup() {
            if (__UcPagerVM != null) {
                __UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                __UcPagerVM.Cleanup();
            }

            base.Cleanup();
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<IISLstViewModel>(TypeKey);
        }

        public override void Preload() {
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        public override void Run_SearchCommand() {
            UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.IISLST;
            ModuleTitle = Lang.typeIISLst_Core;
            TitleName = Lang.typeIISLst_Core;

            base.Set_ViewModel();
        }
    }
}