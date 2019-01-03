using System.Collections.Generic;
using System.Linq;
using System.Windows;
using System.Collections.ObjectModel;

using RollsMary.Base.Model;
using RollsMary.Base.Service;
using RollsMary.Base.BaseService;

using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using RollsMary.Share.Global;


namespace RollsMary.Base.ViewModel {

    public class SearchPanelConfigViewModel : ViewModelBase {

        private IBaseRepository __repository;

        public SearchPanelConfigViewModel(IBaseRepository pRepository) { __repository = pRepository; }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.SEARCHPANELCONFIG;
            ModuleTitle = "";
            TitleName = "";

            base.Set_ViewModel();
        }

        public override void Preload() {

            wDept = LoginInfo.wDept;

            Dept_Enabled = LoginInfo.wDept == "IT";

            Load_Data((SearchPanelConfigModel)ParamIn);
            SearchPanelVM.SearchPanelModel = ((SearchPanelConfigModel)ParamIn).pSearchPanelViewModel.SearchPanelModel;
            SearchPanelVM.ConfigFuncfionCd = ((SearchPanelConfigModel)ParamIn).pSearchPanelViewModel.ConfigFuncfionCd;
            SearchPanelVM.VisAdv = Visibility.Visible;

            base.Preload();
        }

        #region UC

        private SearchPanelViewModel __spvm = new SearchPanelViewModel();
        public SearchPanelViewModel SearchPanelVM { get { return __spvm; } set { Set(() => SearchPanelVM, ref __spvm, value); } }

        #endregion

        #region Command

        public override void Run_ResetCommand() {
            SearchPanelVM.Reset();
            base.Run_ResetCommand();
        }

        public override void Run_AddCommand() {
            New_Data();
            base.Run_AddCommand();
        }

        public override bool Before_SaveCommand() {
            if (string.IsNullOrEmpty(FunctionFilterRecord.wFilterGrp)) {
                ShowMessage(DialogType.Caution, Lang.global_msgMissData);
                return false;
            }
            if (string.IsNullOrEmpty(FunctionFilterRecord.wName)) {
                ShowMessage(DialogType.Caution, Lang.global_msgMissData);
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            Save_Data();
            base.Run_SaveCommand();
        }

        public override bool Before_DelCommand() {
            if (FunctionFilterRecord.RowID <= 0) {
                return false;
            }
            return base.Before_DelCommand();
        }
        public override void Run_DelCommand() {
            Del_Data();
            base.Run_DelCommand();
        }

        #endregion

        #region Data Binding

        private ObservableCollection<GetFunctionFilterResult> __FunctionFilterData;
        public ObservableCollection<GetFunctionFilterResult> FunctionFilterData { get { return __FunctionFilterData; } set { Set(() => FunctionFilterData, ref __FunctionFilterData, value); } }

        private GetFunctionFilterResult __FunctionFilterRecord;
        public GetFunctionFilterResult FunctionFilterRecord {
            get { return __FunctionFilterRecord; }
            set {
                Set(() => FunctionFilterRecord, ref __FunctionFilterRecord, value);
                if (value != null) {
                    SearchPanelVM.Set_Config(value.wFilter);
                }
            }
        }

        private string __wDept;

        public string wDept {
            get { return __wDept; }
            set {
                Set(() => wDept, ref __wDept, value);
                Load_Data((SearchPanelConfigModel)ParamIn);
            }
        }

        private bool __Dept_Enabled = false;

        public bool Dept_Enabled {
            get { return __Dept_Enabled; }
            set { Set(()=> Dept_Enabled, ref __Dept_Enabled, value); }
        }


        #endregion

        #region Function

        private async void Load_Data(SearchPanelConfigModel pParam) {
            IsBusy = true;

            try {

                GetFunctionFilterRp _u = await __repository.GetFunctionFilter(new GetFunctionFilterRt() {
                    pFunctionCd = pParam.bFunctionCd,
                    pDept = wDept,
                    pLineGrp = LoginInfo.wLineGrp ?? string.Empty,
                    pStatus = 'B'
                });

                if (_u.wRecordCount > 0) {
                    FunctionFilterData = new ObservableCollection<GetFunctionFilterResult>(_u.wLst);
                    FunctionFilterRecord = FunctionFilterData.FirstOrDefault();
                } else {
                    FunctionFilterData = new ObservableCollection<GetFunctionFilterResult>();
                    New_Data();
                }

            } finally {
                IsBusy = false;
            }
        }

        private void Save_Data() {
            IsBusy = true;

            FunctionFilterRecord.wFilter = SearchPanelVM.Get_Config();
            FunctionFilterRecord.wUpdBy = UpdateUserRid ?? 0;
            FunctionFilterRecord.wDept = wDept;

            try {

                SetFunctionFilterRp _u = __repository.SetFunctionFilter(new SetFunctionFilterRt() {
                    pLst = new List<GetFunctionFilterResult>() { FunctionFilterRecord }.ToArray(),
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bActionType = FunctionFilterRecord.RowID == 0 ? 'I' : 'U'

                });

                if (_u.ErrCode == 0) {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    Load_Data((SearchPanelConfigModel)ParamIn);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + " " + _u.msgInfo);
                }

            } finally {
                IsBusy = false;
            }
        }

        private void New_Data() {
            FunctionFilterRecord = new GetFunctionFilterResult() {
                RowID = 0,
                wLineGrp = LoginInfo.wLineGrp ?? string.Empty,
                wDept = LoginInfo.wDept ?? string.Empty,
                wFunctionCd = SearchPanelVM.ConfigFuncfionCd,
                wFilter = "",
                wStatus = 'A'
            };
        }

        private void Del_Data() {
            IsBusy = true;

            try {

                SetFunctionFilterRp _u = __repository.SetFunctionFilter(new SetFunctionFilterRt() {
                    pLst = new List<GetFunctionFilterResult>() { FunctionFilterRecord }.ToArray(),
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bActionType = 'D'
                });

                if (_u.ErrCode == 0) {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    Load_Data((SearchPanelConfigModel)ParamIn);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + " " + _u.msgInfo);
                }

            } finally {
                IsBusy = false;
            }
        }

        #endregion

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm

            base.Cleanup();
        }




    }
}