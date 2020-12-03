using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Base.Service;
using RollsMary.Base.ViewModel;
using RollsMary.Master.MasterService;
using RollsMary.Master.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows.Input;


namespace RollsMary.Master.ViewModel {
    public class RollingCentreSpecialSetLstViewModel : ViewModelBase {
        public override void Cleanup() {
            if (_spvm != null) {
                _spvm.Cleanup();
            }
            base.Cleanup();
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RollingCentreSpecialSetLstViewModel>(TypeKey);
        }

        #region private properties
        private BaseRepository __brepository = new BaseRepository();
        private IMasterRepository _repository;
        private string __tmpAgentCode = "";

        private DataList<GetRollingCentreSpecialSetListResult> __tmpRollingCentreSpecialSetLst = new DataList<GetRollingCentreSpecialSetListResult>();

        public RollingCentreSpecialSetLstViewModel(IMasterRepository pRepository) {
            _repository = pRepository;
        }

        #endregion

        #region getter and setter
        //search panel
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(FunctionCd) {
                        SearchPanelModel = new List<Base.Model.SearchPanelModel>()
                    };

                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.AgentCode, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList1,
                        pSeq = 2,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ShowType = UcListShowType.ComboBox,
                        pUcList_ItemList = Share.Global.OptionLst.ActiveStatusLst.OptionsAll,
                        pUcList_ItemListName = Lang.global_txtStatus

                    });
                    _spvm.UcList1VM.SelectedValue = "A";
                }
                return _spvm;
            }
        }

        //command
        private ICommand _getAgentCommand;
        public ICommand GetAgentCommand {
            get {
                if (_getAgentCommand == null) {
                    _getAgentCommand = new RelayCommand<object>((param) => OnGetAgentCommand((param as string)));
                }
                return _getAgentCommand;
            }
        }
        private ICommand _selectionChangedCommand;
        public ICommand SelectionChangedCommand {
            get {
                try {
                    return _selectionChangedCommand ?? new RelayCommand(() => OnSelectionChangedCommand());
                }
                catch (Exception ex) {
                    ShowMessage(DialogType.Error, ex.Message);
                }
                return null;
            }
        }

        private ICommand __DelCommand;

        public ICommand DelCommand {
            get {
                if (__DelCommand == null) {
                    __DelCommand = new RelayCommand<object>((param) => Del_Data((GetRollingCentreSpecialSetListResult)param));
                }
                return __DelCommand;
            }
        }
        private RelayCommand<object> __MoveNextCommand;
        public RelayCommand<object> MoveNextCommand {
            get {
                return __MoveNextCommand ??
                       (__MoveNextCommand =
                           new RelayCommand<object>((param) => MoveNext(param))
                       );
            }
        }


        private DataList<GetRollingCentreSpecialSetListResult> _rollingCentreSpecialSetLst;
        public DataList<GetRollingCentreSpecialSetListResult> RollingCentreSpecialSetLst {
            get { return _rollingCentreSpecialSetLst; }
            set { Set(() => RollingCentreSpecialSetLst, ref _rollingCentreSpecialSetLst, value); }
        }

        private GetRollingCentreSpecialSetListResult _selectedRollingCentreSpecialSet = null;
        public GetRollingCentreSpecialSetListResult SelectedRollingCentreSpecialSet {
            get { return _selectedRollingCentreSpecialSet; }
            set { Set(() => SelectedRollingCentreSpecialSet, ref _selectedRollingCentreSpecialSet, value); }
        }

        #endregion

        #region public method
        public override void MoveNext() {
            base.MoveNext();
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.ROLLINGCENTRESPECIALSETLST; //insert record 
            ModuleTitle = Lang.typeROLLINGCENTRESPECIALSETLST_Core;
            TitleName = Lang.typeROLLINGCENTRESPECIALSETLST_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Preload_Data();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        public override void Run_SearchCommand() {
            Load_Data();
            base.Run_SearchCommand();
        }

        public override void Run_AddCommand() {

            Insert_Data();

            base.Run_AddCommand();
        }

        public override void Run_ResetCommand() {
            Run_Base_Command(CommandLst.SearchCommand);

            base.Run_ResetCommand();
        }

        public override bool Before_SaveCommand() {
            string duplicateRollingCentreSpecialSetLst = "";
            if (RollingCentreSpecialSetLst.GetChange().Count == 0) {
                ShowMessage(DialogType.Caution, Lang.global_msgNoChange);
                return false;
            }
            if (RollingCentreSpecialSetLst.GetChange().Any(x => string.IsNullOrEmpty(x.AgentCodeIn))) {
                ShowMessage(DialogType.Caution, Lang.msgInfoInputMissing);
                return false;
            }
            if (RollingCentreSpecialSetLst.GetChange().Any(x => x.RecStatus == '\0')) {
                ShowMessage(DialogType.Caution, Lang.msgInfoInputMissing);
                return false;
            }
            if (RollingCentreSpecialSetLst.GetChange().Any(x => x.IncludeType == null)) {
                ShowMessage(DialogType.Caution, Lang.msgInfoInputMissing);
                return false;
            }
            foreach (GetRollingCentreSpecialSetListResult x in RollingCentreSpecialSetLst.GetChange()) {
                if (__tmpRollingCentreSpecialSetLst.Any(t => t.AgentCodeIn == x.AgentCodeIn) && x.RowID == 0) {
                    duplicateRollingCentreSpecialSetLst += " " + x.AgentCode_Display + " " + x.AgentCName + " ,";
                }
            }
            if (!string.IsNullOrEmpty(duplicateRollingCentreSpecialSetLst)) {
                ShowMessage(DialogType.Caution, Lang.global_msgDuplicateAgent + " : " + duplicateRollingCentreSpecialSetLst.TrimEnd(','));
                return false;
            }
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            Save_Data();
            base.Run_SaveCommand();
        }

        public void OnGetAgentCommand(string pInputAgentCode) {
            if (SelectedRollingCentreSpecialSet != null) {
                pInputAgentCode = pInputAgentCode ?? SelectedRollingCentreSpecialSet.AgentCode_Display;
                if (!string.IsNullOrEmpty(pInputAgentCode)) {
                    if (pInputAgentCode != __tmpAgentCode) {
                        GetAgentByAgentCodeUCRt _rt = new GetAgentByAgentCodeUCRt() {
                            pLineGrp = LoginInfo.wLineGrp,
                            pAgentCode = pInputAgentCode ?? "",
                            pAgentCodeIn = "",
                            pAgentType = "",
                            pCompNo = LoginInfo.wCompNo,
                            pLocation = LoginInfo.wLocation,
                            pUserRid = LoginInfo.wUserRid,
                            pIncludeTerminate = ""
                        };
                        GetAgentByAgentCodeUCRp _rtn = __brepository.GetAgentByAgentCodeUC(_rt);
                        if (_rtn.mAgentData != null) {
                            SelectedRollingCentreSpecialSet.AgentCodeIn = _rtn.mAgentData.wAgentCodeIn;
                            SelectedRollingCentreSpecialSet.AgentCode_Display = _rtn.mAgentData.wAgentCode_Display;
                            SelectedRollingCentreSpecialSet.AgentCName = _rtn.mAgentData.wCName;
                            __tmpAgentCode = _rtn.mAgentData.wAgentCode_Display;
                        }
                        else {
                            SelectedRollingCentreSpecialSet.AgentCodeIn = "";
                            SelectedRollingCentreSpecialSet.AgentCode_Display = "";
                            SelectedRollingCentreSpecialSet.AgentCName = "";
                            __tmpAgentCode = "";
                        }

                    }

                }

            }
        }


        #endregion public method


        #region private method
        private async void Preload_Data() {
            try {
                GetRollingCentreSpecialSetLstRp _u = await _repository.GetRollingCentreSpecialSetLstAsync(new GetRollingCentreSpecialSetLstRt() {
                    pAgentCodeIn = "",
                    pStatus = 'N'//All
                });
                if (_u.wRecordCount > 0) {
                    __tmpRollingCentreSpecialSetLst = new DataList<GetRollingCentreSpecialSetListResult>(_u.wLst);
                }
                else {
                    __tmpRollingCentreSpecialSetLst = new DataList<GetRollingCentreSpecialSetListResult>();
                }



            }
            catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }

        private async void Load_Data() {
            try {
                IsBusy = true;
                GetRollingCentreSpecialSetLstRp _u = await _repository.GetRollingCentreSpecialSetLstAsync(new GetRollingCentreSpecialSetLstRt {
                    pAgentCodeIn = !string.IsNullOrEmpty(_spvm.UcAgentCodeVM.wAgentCodeIn) ? _spvm.UcAgentCodeVM.wAgentCodeIn : "",
                    pStatus = !string.IsNullOrEmpty(_spvm.UcList1VM.SelectedValue) ? Convert.ToChar(_spvm.UcList1VM.SelectedValue) : 'N' // N = Get All Status
                });
                if (_u.wRecordCount > 0) {
                    RollingCentreSpecialSetLst = new DataList<GetRollingCentreSpecialSetListResult>(_u.wLst);
                    if (_spvm != null) {
                        _spvm.ShowShortSearchPanel();
                    }
                }
                else {
                    RollingCentreSpecialSetLst = new DataList<GetRollingCentreSpecialSetListResult>();
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            }
            catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
            finally {
                IsBusy = false;
            }

        }

        private void Insert_Data() {

            RollingCentreSpecialSetLst.Add(new GetRollingCentreSpecialSetListResult() {
                RowID = 0,
                CrtTimestamp = DateTime.UtcNow.AddHours(8),
                UpdDT = DateTime.UtcNow.AddHours(8),
                RecStatus = 'A'
            });

        }

        private async void Save_Data() {
            try {
                IsBusy = true;
                DataList<GetRollingCentreSpecialSetListResult> UpdateData = RollingCentreSpecialSetLst.GetChange();
                foreach (GetRollingCentreSpecialSetListResult item in UpdateData) {
                    item.UpdBy = UpdateUserRid ?? 0;
                    item.UpdDT = DateTime.UtcNow.AddHours(8);
                }
                SetProcessRollingCentreSpecialSetRp _u = await _repository.SetProcessRollingCentreSpecialSetAsync(new SetProcessRollingCentreSpecialSetRt() {
                    pData = UpdateData.ToArray()
                });
                if (_u.ErrCode == 0) {
                    Preload_Data();
                    Load_Data();
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                }
                else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + _u.msg);
                }
            }
            catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
            finally {
                IsBusy = false;
            }

        }


        private void OnSelectionChangedCommand() {
            if (SelectedRollingCentreSpecialSet != null) {
                __tmpAgentCode = string.IsNullOrEmpty(SelectedRollingCentreSpecialSet.AgentCode_Display) ? "" : SelectedRollingCentreSpecialSet.AgentCode_Display;
            }
            else {
                __tmpAgentCode = "";
            }

        }

        private void Del_Data(GetRollingCentreSpecialSetListResult pItem) {
            RollingCentreSpecialSetLst.Remove(pItem);
        }

        #endregion

    }
}
