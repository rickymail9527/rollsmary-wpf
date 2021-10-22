using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Base.Service;
using RollsMary.Base.ViewModel;
using RollsMary.Marketing.MarketingService;
using RollsMary.Marketing.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Marketing.ViewModel {
    public class AgentMDLstViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<AgentMDLstViewModel>(TypeKey);
        }

        #region private properties
        private BaseRepository __brepository = new BaseRepository();

        private IMarketingRepository __repository;

        private string __tmpAgentCode = "";

        private DataList<GetAgentMDResult> __tmpAgentMDLst = new DataList<GetAgentMDResult>();

        #endregion

        public AgentMDLstViewModel(IMarketingRepository pRepository) {
            __repository = pRepository;
            ShowNameColumnCommand = new RelayCommand(OnShowNameColumnCommand);
        }

        #region getter and setter

        //Search Panel
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();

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

        //Command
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
                } catch (Exception ex) {
                    ShowMessage(DialogType.Error, ex.Message);
                }
                return null;
            }
        }

        private ICommand __DelCommand;

        public ICommand DelCommand {
            get {
                if (__DelCommand == null) {
                    __DelCommand = new RelayCommand<object>((param) => Del_Data((GetAgentMDResult)param));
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

        public RelayCommand ShowNameColumnCommand { get; private set; }

        private bool __VisNameColumn = false;

        public bool VisNameColumn {
            get { return __VisNameColumn; }
            set { Set(() => VisNameColumn, ref __VisNameColumn, value); }
        }

        public void OnGetAgentCommand(string pInputAgentCode) {


            if (SelectedAgentMD != null) {
                /*
                    pInputAgentCode = null          mean LostFocus
                    pInputAgentCode have value      mean Enter
                */
                pInputAgentCode = pInputAgentCode ?? SelectedAgentMD.wAgentCode_Display;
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
                            SelectedAgentMD.wAgentCodeIn = _rtn.mAgentData.wAgentCodeIn;
                            SelectedAgentMD.wAgentCode_Display = _rtn.mAgentData.wAgentCode_Display;
                            SelectedAgentMD.wCName = _rtn.mAgentData.wCName;
                            __tmpAgentCode = _rtn.mAgentData.wAgentCode_Display;
                        } else {
                            SelectedAgentMD.wAgentCodeIn = "";
                            SelectedAgentMD.wAgentCode_Display = "";
                            SelectedAgentMD.wCName = "";
                            __tmpAgentCode = "";
                        }
                    }
                } else {
                    SelectedAgentMD.wAgentCodeIn = "";
                    SelectedAgentMD.wAgentCode_Display = "";
                    SelectedAgentMD.wCName = "";
                    __tmpAgentCode = "";
                }
            }

        }

        //
        private DataList<GetAgentMDResult> __agentMDLst = new DataList<GetAgentMDResult>();
        public DataList<GetAgentMDResult> AgentMDLst { get { return __agentMDLst; } set { Set(() => AgentMDLst, ref __agentMDLst, value); } }

        private GetAgentMDResult __selectedAgentMD = null;
        public GetAgentMDResult SelectedAgentMD {
            get { return __selectedAgentMD; }
            set { Set(() => SelectedAgentMD, ref __selectedAgentMD, value); }
        }

        #endregion

        #region public method

        public override void MoveNext() {
            base.MoveNext();
        }

        public override void Set_ViewModel() {

            FunctionCd = ViewModelCode.AGENTMDLST;
            ModuleTitle = Lang.typeAGENTMDLST_Core;
            TitleName = Lang.typeAGENTMDLST_Core;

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



        public override void Run_ResetCommand() {
            Run_Base_Command(CommandLst.SearchCommand);

            base.Run_ResetCommand();
        }

        public override void Run_AddCommand() {

            Insert_Data();

            base.Run_AddCommand();
        }

        public override bool Before_SaveCommand() {

            string duplicateAgentList = "";

            if (AgentMDLst.GetChange().Count == 0) {
                ShowMessage(DialogType.Caution, Lang.global_msgNoChange);
                return false;
            }

            if (AgentMDLst.GetChange().Any(x => string.IsNullOrEmpty(x.wAgentCodeIn))) {
                ShowMessage(DialogType.Caution, Lang.msgInfoInputMissing);
                return false;
            }

            if (AgentMDLst.GetChange().Any(x => x.wStatus == '\0')) {
                ShowMessage(DialogType.Caution, Lang.msgInfoInputMissing);
                return false;
            }

            if (AgentMDLst.GetChange().Any(x => x.wType == null)) {
                ShowMessage(DialogType.Caution, Lang.msgInfoInputMissing);
                return false;
            }

            foreach (var x in AgentMDLst.GetChange()) {
                if (__tmpAgentMDLst.Any(t => t.wAgentCodeIn == x.wAgentCodeIn && t.wType == x.wType) && x.RowID == 0)
                    duplicateAgentList += " " + x.wAgentCode_Display + " " + x.wCName + " ,";
            }
            if (!string.IsNullOrEmpty(duplicateAgentList)) {
                ShowMessage(DialogType.Caution, Lang.global_msgDuplicateAgent + " : " + duplicateAgentList.TrimEnd(','));
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {

            Save_Data();

            base.Run_SaveCommand();
        }



        #endregion public method

        #region private method
        private async void Preload_Data() {
            try {
                GetAgentMDRp _u = await __repository.GetAgentMDAsync(new GetAgentMDRt() {
                    pAgentCodeIn = "",
                    pStatus = 'N' //All
                });

                if (_u.wRecordCount > 0) {
                    __tmpAgentMDLst = new DataList<GetAgentMDResult>(_u.wLst);
                } else {
                    __tmpAgentMDLst = new DataList<GetAgentMDResult>();
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }


        private async void Load_Data() {
            try {
                IsBusy = true;

                GetAgentMDRp _u = await __repository.GetAgentMDAsync(new GetAgentMDRt() {
                    pAgentCodeIn = !string.IsNullOrEmpty(_spvm.UcAgentCodeVM.wAgentCodeIn) ? _spvm.UcAgentCodeVM.wAgentCodeIn : "",
                    pStatus = !string.IsNullOrEmpty(_spvm.UcList1VM.SelectedValue) ? Convert.ToChar(_spvm.UcList1VM.SelectedValue) : 'N' // N = Get All Status
                });

                if (_u.wRecordCount > 0) {
                    AgentMDLst = new DataList<GetAgentMDResult>(_u.wLst);
                    if (_spvm != null)
                        _spvm.ShowShortSearchPanel();
                } else {
                    AgentMDLst = new DataList<GetAgentMDResult>();
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void Insert_Data() {

            AgentMDLst.Add(new GetAgentMDResult() {
                RowID = 0,
                wCurDateTime = DateTime.UtcNow.AddHours(8),
                wUpdDt = DateTime.UtcNow.AddHours(8),
                wStatus = 'A'
            });

        }

        private async void Save_Data() {
            try {
                IsBusy = true;

                DataList<GetAgentMDResult> UpdateData = AgentMDLst.GetChange();
                foreach (var item in UpdateData) {
                    item.wUpdBy = UpdateUserRid ?? 0;
                    item.wUpdDt = DateTime.UtcNow.AddHours(8);
                }

                SetAgentMDRp _u = await __repository.SetAgentMDAsync(new SetAgentMDRt() { bMainCompNo = LoginInfo.wCompMainNo, pData = UpdateData.ToArray() });

                if (_u.ErrCode == 0) {
                    Preload_Data();
                    Load_Data();
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + _u.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void OnSelectionChangedCommand() {
            if (SelectedAgentMD != null) {
                __tmpAgentCode = string.IsNullOrEmpty(SelectedAgentMD.wAgentCode_Display) ? "" : SelectedAgentMD.wAgentCode_Display;
            } else {
                __tmpAgentCode = "";
            }
        }

        private void Del_Data(GetAgentMDResult pItem) {
            AgentMDLst.Remove(pItem);
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pActionType == "SEARCH_SECRET" && pFunctionCd == ViewModelCode.AGENTMDLST) {
                if (pParam.bType == "ShowNameColumn") {
                    VisNameColumn = true;
                    return;
                }
            }
        }

        private void OnShowNameColumnCommand() {

            if (!VisNameColumn) {

                SearchStr = "MD公司卡 - 中文名字";
                Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.AGENTMDLST, bType = "ShowNameColumn" }, ViewModelCode.AGENTMDLST);

                SearchStr = "";

            }
        }








        #endregion
    }
}
