using GalaSoft.MvvmLight.Command;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Agent.ViewModel {
    public class AgentIdentityLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<AgentIdentityLstViewModel>(TypeKey);
        }

        private IAgentRepository __repository;
        private bool __isAdmin;
        public AgentIdentityLstViewModel(IAgentRepository pRepository) { __repository = pRepository; }

        public override void Set_ViewModel() {

            FunctionCd = ViewModelCode.AGENTIDENTITYLST;
            ModuleTitle = Lang.typeAGENTIDENTITYLST_Core;
            TitleName = Lang.typeAGENTIDENTITYLST_Core;

            __isAdmin = LoginInfo.wRoleCd.Contains("Admin");

            base.Set_ViewModel();
        }

        public override void Preload() {

            //Set_CommandEnable(CommandLst.AddCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, false);

            if (!__isAdmin) {
                HideColumns = "1";
            } else {
                HideColumns = "";
            }

            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        #region UC


        #endregion

        #region Command

        public override bool Before_SearchCommand() {
            //SearchStr = __spvm.GetSearchStr();

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            Load_Data();

            base.Run_SearchCommand();
        }

        public override void Run_ResetCommand() {
            //__spvm.Reset();
            Run_Base_Command(CommandLst.SearchCommand);

            base.Run_ResetCommand();
        }

        public override void Run_AddCommand() {

            Insert_Data();

            base.Run_AddCommand();
        }

        public override bool Before_SaveCommand() {

            if (AgentIdentityLstData.GetChangeOnIgnore(new List<string>() { "AgentIdentityOptLst" }).Count == 0) {
                ShowMessage(DialogType.Caution, Lang.global_msgNoChange);
                return false;
            }

            foreach (var item in AgentIdentityLstData.GetChangeOnIgnore(new List<string>() { "AgentIdentityOptLst" })) {
                if (string.IsNullOrEmpty(item.wType)) {
                    ShowMessage(DialogType.Caution, string.Concat(Lang.txtMsgInfoPlsInput, Lang.wType));
                    return false;
                }

                if (AgentIdentityLstData.Where(m => m.RowID != item.RowID && m.wType == item.wType && item.RecordState != "D").Any()) {
                    ShowMessage(DialogType.Caution, string.Concat(Lang.global_msgCannotInputDuplicate, Lang.wType));
                    return false;
                }
            }

            if (AgentIdentityLstData.GetChangeOnIgnore(new List<string>() { "AgentIdentityOptLst" }).Where(q => new string[] { "CF_INACTIVE", "CF_NON_STANDARD" }.Contains(q.wType) ).Count() > 0) {
                Set_FunctionEvent("CHECK_AUTH", "Y", typeof(string));
            } else {
                Set_FunctionEvent("CHECK_AUTH", "N", typeof(string));
            }

            return base.Before_SaveCommand();
        }


        public override void Run_SaveCommand() {

            Save_Data();

            base.Run_SaveCommand();
        }

        private ICommand __DelCommand;

        public ICommand DelCommand {
            get {
                if (__DelCommand == null) {
                    __DelCommand = new RelayCommand<object>((param) => Del_Data((GetAgentIdentityLstResult)param));
                }
                return __DelCommand;
            }
        }

        private ICommand __DeptSelectionChangedCommand;

        public ICommand DeptSelectionChangedCommand {
            get {
                if (__DeptSelectionChangedCommand == null) {
                    __DeptSelectionChangedCommand = new RelayCommand<object>((param) => OnDeptSelectionChanged((GetAgentIdentityLstResult)param));
                }
                return __DeptSelectionChangedCommand;
            }
        }

        private ICommand __TypeSelectionChangedCommand;

        public ICommand TypeSelectionChangedCommand {
            get {
                if (__TypeSelectionChangedCommand == null) {
                    __TypeSelectionChangedCommand = new RelayCommand<object>((param) => OnTypeSelectionChanged((GetAgentIdentityLstResult)param));
                }
                return __TypeSelectionChangedCommand;
            }
        }

        #endregion

        #region Data Binding

        private DataList<GetAgentIdentityLstResult> __AgentIdentityLstData = new DataList<GetAgentIdentityLstResult>();
        public DataList<GetAgentIdentityLstResult> AgentIdentityLstData { get { return __AgentIdentityLstData; } set { Set(() => AgentIdentityLstData, ref __AgentIdentityLstData, value); } }

        private List<GetAgentIdentityLstResult> __DelAgentIdentityLstData = new List<GetAgentIdentityLstResult>();
        public List<GetAgentIdentityLstResult> DelAgentIdentityLstData { get { return __DelAgentIdentityLstData; } set { Set(() => DelAgentIdentityLstData, ref __DelAgentIdentityLstData, value); } }

        private List<Option> __AgentIdentityOptLst = new List<Option>();
        public List<Option> AgentIdentityOptLst { get { return __AgentIdentityOptLst; } set { Set(() => AgentIdentityOptLst, ref __AgentIdentityOptLst, value); } }

        private string __HideColumns = "";
        public string HideColumns {
            get { return __HideColumns; }
            set { Set(() => HideColumns, ref __HideColumns, value); }
        }

        private bool __selecting = false;
        #endregion

        #region Function

        private async void Load_Data() {
            try {
                IsBusy = true;

                GetAgentIdentityLstRp _u = await __repository.GetAgentIdentityLst(new GetAgentIdentityLstRt() { pAgentCodeIn = ParamIn.bAgentCodeIn, pDeptRid = __isAdmin ? 0 : LoginInfo.wDeptRid ?? 0 });
                DelAgentIdentityLstData.Clear();

                if (_u.msg == "OK") {
                    AgentIdentityLstData = new DataList<GetAgentIdentityLstResult>(_u.wLst);
                    //if (SearchPanelVM != null)
                    //    SearchPanelVM.ShowShortSearchPanel();
                } else {
                    AgentIdentityLstData = new DataList<GetAgentIdentityLstResult>();
                }


            } finally {
                IsBusy = false;
            }
        }

        private void Insert_Data() {

            AgentIdentityLstData.Add(new GetAgentIdentityLstResult() {
                wAgentCodeIn = ParamIn.bAgentCodeIn,
                wDeptRid = LoginInfo.wDeptRid ?? 0,
                wDept = LoginInfo.wDept,
                wType = "",
                RowID = DateTime.UtcNow.AddHours(8).Ticks * -1,
                wUpdBy = 0,
                wAuthBy = 0,
                wValue = "Y",
                RecordState = "I",
                wUpdDt = DateTime.UtcNow.AddHours(8),
                wCurDateTime = DateTime.UtcNow.AddHours(8),
            });

        }

        private void Del_Data(GetAgentIdentityLstResult pItem) {
            AgentIdentityLstData.Remove(pItem);

            if (pItem.RowID > 0) {
                pItem.RecordState = "D";
                DelAgentIdentityLstData.Add(pItem);
            }
        }

        private void OnTypeSelectionChanged(GetAgentIdentityLstResult selection) {
            var _item = DelAgentIdentityLstData.Where(m => m.wType == selection.wType).FirstOrDefault();

            if (_item != null && !__selecting && AgentIdentityLstData != null && AgentIdentityLstData.Where(r => r == selection).Count() > 0) {
                __selecting = true;
                AgentIdentityLstData.Remove(selection);
                AgentIdentityLstData.Add(_item);

                DelAgentIdentityLstData.Remove(_item);
            }

            __selecting = false;
        }

        private void OnDeptSelectionChanged(GetAgentIdentityLstResult selection) {
            var _rid = Share.Global.OptionLst.DepartmentLst.Options.Where(m => m.Key == selection.wDept).Select(s => s.KeyID).First();
            var _type = "AG_ID_" + selection.wDept;

            selection.wDeptRid = _rid != null ? (long)_rid : 0;
            selection.AgentIdentityOptLst = Func.Get_ValueSourceLineGrp(_type.Length > 15 ? _type.Substring(0, 15) : _type, false);
        }

        private async void Save_Data() {
            try {
                IsBusy = true;
                DataList<GetAgentIdentityLstResult> UpdateData = AgentIdentityLstData.GetChangeOnIgnore(new List<string>() { "AgentIdentityOptLst" });

                foreach (var item in UpdateData) {
                    item.wUpdBy = UpdateUserRid ?? 0;
                    item.wAuthBy = UpdateAuthRid ?? 0;
                }
                string _u = await __repository.SetAgentIdentity(new SetAgentIdentityRt() { bMainCompNo = LoginInfo.wCompMainNo, pData = UpdateData.ToArray() });

                if (_u == "OK") {
                    SendStarSMS();
                    Load_Data();
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + _u);
                }

            } catch (Exception ex) {

                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);

            } finally {
                IsBusy = false;
            }
        }

        private void SendStarSMS() {
            string _contentChangeStr = "";
            _contentChangeStr += Environment.NewLine;

            if (ParamIn.bData is GetAgentSummaryResult && AgentIdentityLstData.GetChangeOnIgnore(new List<string>() { "AgentIdentityOptLst" }).Any(q => q.wType == "STAR" && (q.RecordState == "I" || q.RecordState == "D"))) {
                GetAgentIdentityLstResult _model = AgentIdentityLstData.GetChangeOnIgnore(new List<string>() { "AgentIdentityOptLst" }).Where(q => q.wType == "STAR").FirstOrDefault();
                GetAgentSummaryResult _agent = ParamIn.bData as GetAgentSummaryResult;

                _contentChangeStr += "<wtxtMarketLevelType>： ";
                if (_model.RecordState == "I") {
                    _contentChangeStr += "<wtxtNo> -> <wtxtYes>";
                } else if (_model.RecordState == "D") {
                    _contentChangeStr += "<wtxtYes> -> <wtxtNo>";
                }
                _contentChangeStr += Environment.NewLine;

                List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();

                Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                _smsModel.wAgentCodeIn = ParamIn.bAgentCodeIn;
                _smsModel.SMSType = SMSTemplateType.SMS_AGENTTYPE;
                _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                _smsModel.ActionType = 'I';

                Share.Models.SMS.SMSAgentUpdateModel _smsTmp = new Share.Models.SMS.SMSAgentUpdateModel();
                _smsTmp.wAgentCode = _agent.wAgentCode;
                _smsTmp.wAgentCName = _agent.wCName;
                _smsTmp.wAgentEName = _agent.wEName;
                _smsTmp.wChangedContent = _contentChangeStr;
                _smsTmp.wCageCName = LoginInfo.wCageCName;
                _smsTmp.wCageEName = LoginInfo.wCageEName;
                _smsTmp.wCurDateTime = DateTime.UtcNow.AddHours(8);
                _smsModel.pAgnetUpdateModel = _smsTmp;
                _smsModel.pUpdBy = base.UpdateUserRid ?? 0;

                smsModelList.Add(_smsModel);
                BaseSetSMS(smsModelList);
            }
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {

            if (pFunctionCd == "Pop_Dialog_Message") {
                if (pRtnType == PopupResultType.Success) {
                    //Load_Data();
                    Run_Base_Command(CommandLst.SearchCommand);
                }
            }

            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }

        #endregion

    }



}