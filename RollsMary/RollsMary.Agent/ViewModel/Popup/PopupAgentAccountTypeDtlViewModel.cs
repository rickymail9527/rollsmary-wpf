using GalaSoft.MvvmLight.Messaging;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Agent.ViewModel.Popup {
    public class PopupAgentAccountTypeDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            if (_UcAgentCodeVM != null) {
                _UcAgentCodeVM.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupAgentAccountTypeDtlViewModel>(TypeKey);
        }

        private IAgentRepository __repository;

        public PopupAgentAccountTypeDtlViewModel(IAgentRepository pRepository) {
            __repository = pRepository;
        }

        private RollsMary.Base.ViewModel.UserControls.UcAgentViewModel _UcAgentCodeVM;
        public RollsMary.Base.ViewModel.UserControls.UcAgentViewModel UcAgentCodeVM {
            get {
                //Load when using control
                if (_UcAgentCodeVM == null) {
                    _UcAgentCodeVM = new RollsMary.Base.ViewModel.UserControls.UcAgentViewModel(this.FunctionCd);
                }
                return _UcAgentCodeVM;
            }
        }

        private GetAgent_ByKeyResult _agentDtlResult;
        public GetAgent_ByKeyResult AgentDtlResult {
            get {
                return _agentDtlResult;
            }
            set {
                Set(() => AgentDtlResult, ref _agentDtlResult, value);
            }
        }

        private string __wAccountType_Org;
        public string wAccountType_Org {
            get { return __wAccountType_Org; }
            set {
                Set(() => wAccountType_Org, ref __wAccountType_Org, value);
            }
        }

        private GetAgentUpLvlAccountTypeByAgentCodeInResult __AgentInfo_UpLvl;
        public GetAgentUpLvlAccountTypeByAgentCodeInResult AgentInfo_UpLvl {
            get { return __AgentInfo_UpLvl; }
            set {
                Set(() => AgentInfo_UpLvl, ref __AgentInfo_UpLvl, value);
            }
        }
        private string __EditRemark;
        public string EditRemark {
            get { return __EditRemark; }
            set {
                Set(() => EditRemark, ref __EditRemark, value);
            }
        }
        public List<Option> AgentAccountTypeLst {
            get {
                return Share.Global.OptionLst.AgentAccountTypeLst.Options_AccountTypeAll.ToList();
            }
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.POPUPAGENTACCOUNTTYPEDTL;
            //SetDtlTitleName(Lang.txtAgentExtMembership);
            TitleName = Lang.txtUpdateAgentAccountType;
            ModuleTitle = Lang.txtUpdateAgentAccountType;

            base.Set_ViewModel();
        }

        public override void Preload() {
            if (!string.IsNullOrWhiteSpace(ParamIn.bAgentCodeIn)) {
                LoadAgent();
            }

            base.Preload();
        }

        public override void Run_SaveCommand() {
            //2019-05-30  save 的時候, 需要行動碼. 有時會顯示出要求行動碼, 但是會有時閃走左.,
            //2019-5-29 Poup時Click有填經手人, 再Save時就不會再操作,所以加上,不管外面有沒填過, 都再填一次
            //if (RollsMary.Share.Global.LoginInfo.RoleFunctionList.Where(s => s.wFunctionCd == this.FunctionCd && s.wActionType == "VIEW" && s.wChkStaffCard == 'Y').Count() > 0) {
            Check_ActionCodeProcess(ActionType.UPDATE.ToString(), null, FunctionCd, null, false);
            //} else {
            //    //外面沒填經手人, 本身會彈經手人, 避免彈兩次
            //    SaveData();
            //}

            base.Run_SaveCommand();
        }
        //2019-05-28 加上經手人check
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pActionType == ActionType.UPDATE.ToString()) {
                SaveData();
            }
        }

        private async void LoadAgent() {
            try {
                IsBusy = true;
                GetAgent_ByKeyRp _rp = await __repository.GetAgent_ByKey(null, ParamIn.bAgentCodeIn);
                if (_rp != null && _rp.msg == "OK" && _rp.wResult != null) {
                    AgentDtlResult = _rp.wResult;
                    UcAgentCodeVM.wAgentCodeIn = AgentDtlResult.wAgentCodeIn;
                    __wAccountType_Org = _rp.wResult.wAccountType;

                    //2019-20-25  取上線信息，用於保存判斷
                    var _rp2 = await __repository.GetAgentUpLvlAccountTypeByAgentCodeIn(new GetByAgentCodeIn { pAgentCodeIn = UcAgentCodeVM.wAgentCodeIn });
                    if (_rp2 != null && _rp2.msg == "OK") {
                        AgentInfo_UpLvl = _rp2.wLst.FirstOrDefault();
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\r\n" + _rp.msg);
                    }

                    if (AgentDtlResult.wStatus == 'I' || AgentDtlResult.wStatus == 'T') {
                        ShowMessage(DialogType.Error, Lang.msgCannotSaveInactiveAndTerminate);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\r\n" + _rp.msg);
                }

            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\r\n" + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        public override bool Before_SaveCommand() {
            if (AgentDtlResult == null) {
                return false;
            }

            if (AgentDtlResult.wStatus == 'I' || AgentDtlResult.wStatus == 'T') {
                ShowMessage(DialogType.Error, Lang.msgCannotSaveInactiveAndTerminate);
                return false;
            }

            if (string.IsNullOrWhiteSpace(EditRemark)) {
                ShowMessage(DialogType.Error, Lang.msgInfoPlsInput + Lang.global_txtRemark);
                return false;
            }

            if (string.IsNullOrWhiteSpace(AgentDtlResult.wAccountType)) {
                ShowMessage(DialogType.Error, Lang.statusPlsSelect + Lang.wAccountType);
                return false;
            }

            //2019-10-16 OP#33693 [新會籍] 手動編輯會籍功能優化 1.再沒有任何升降級的限制，任何level都可以隨時更改會籍 2.身份限制還是存在，上線是代理，下線必是尊盈，上線是玩家，下線必定是尊悅，如果上線是股東，下線只能是尊盈3.可save同層級
            string sNew = AgentDtlResult.wAccountType.Substring(0, 1);
            if (AgentInfo_UpLvl.wIsShareAgent == "Y") {
                if (sNew != "S") {
                    ShowMessage(DialogType.Error, Lang.msgEditAgentTypeErr1);
                    return false;
                }
            } else if (AgentInfo_UpLvl.wIsShareAgentLvl == "Y" || AgentInfo_UpLvl.wAgentTypeLvl == "AGENT") {
                if (sNew != "N" && sNew != "A") {
                    if (AgentInfo_UpLvl.wAgentLevel <= 3) {
                        ShowMessage(DialogType.Error, Lang.msgEditAgentTypeErr2);
                    } else {
                        ShowMessage(DialogType.Error, Lang.msgEditAgentTypeErr3);
                    }
                    return false;
                }
            } else {
                if (sNew != "N" && sNew != "G") {
                    if (AgentInfo_UpLvl.wAgentLevel <= 3) {
                        ShowMessage(DialogType.Error, Lang.msgEditAgentTypeErr4);
                    } else {
                        ShowMessage(DialogType.Error, Lang.msgEditAgentTypeErr5);
                    }
                    return false;
                }
            }


            //2019-10-16 OP#33693 去掉下列判斷條件

            //if (AgentDtlResult.wAccountType == wAccountType_Org) {
            //    ShowMessage(DialogType.Error, Lang.msgEditAgentTypeNoChange);
            //    return false;
            //}

            //string sNew = AgentDtlResult.wAccountType.Substring(0, 1);
            //string sOld = string.IsNullOrWhiteSpace(wAccountType_Org) ? "" : wAccountType_Org.Substring(0, 1);
            //string sUpLvl = string.IsNullOrWhiteSpace(wAccountType_UpLvl) ? "" : wAccountType_UpLvl.Substring(0, 1);

            //2019-09-10 10:18:05 OP#33491, LEVEL3的尊悅戶口可以更改到任何級別（尊悅標準，尊悅星級，尊悅王者），尊華會可以改到尊悅層級 
            //級別說明:N 尊華,G 尊悅, A 尊盈,S 尊皇
            //if (AgentDtlResult.wAgentLevel < 3) {
            //    if (sOld == "A" && sNew == "N") {
            //        ShowMessage(DialogType.Error, Lang.msgEditAgentTypeLevel3ErrA);
            //        return false;
            //    } else if (!(sOld == "G" && sNew == "N")) {
            //        ShowMessage(DialogType.Error, Lang.msgEditAgentTypeLevel3Err);
            //        return false;
            //    }
            //} else if (AgentDtlResult.wAgentLevel == 3) {
            //    if (sOld == "A" && sNew == "N") {
            //        ShowMessage(DialogType.Error, Lang.msgEditAgentTypeLevel3ErrA);
            //        return false;
            //    } else if (!((sOld == "G" && sNew == "N") || (sOld == "G" && sNew == "G") || (sOld == "N" && sNew == "G"))) {
            //        ShowMessage(DialogType.Error, Lang.msgEditAgentTypeLevel3Err);
            //        return false;
            //    }
            //} else {
            //    if (!(sNew == "N"
            //        || (sOld == "A" && sNew == "A")
            //        || (sOld == "G" && sNew == "G")
            //        || (sOld == "N" && sNew == "A" && (sUpLvl == "A" || sUpLvl == "S"))
            //        || (sOld == "N" && AgentDtlResult.wAccountType == "G01" && sUpLvl == "G"))) {
            //        ShowMessage(DialogType.Error, Lang.msgEditAgentTypeErr);
            //        return false;
            //    }
            //}

            return base.Before_SaveCommand();
        }

        private async void SaveData() {
            IsBusy = true;
            try {
                var _rtn = await __repository.SetProcessAgentAccountType(new SetProcessAgentAccountTypeRt {
                    pAgentCodeIn = AgentDtlResult.wAgentCodeIn,
                    pAccountType = AgentDtlResult.wAccountType,
                    pRemark = EditRemark,
                    pUpdBy = (base.UpdateUserRid ?? 0),
                    bMainCompNo = RollsMary.Share.Global.LoginInfo.wCompMainNo
                });

                if (_rtn.msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    //refresh查數易AccountType
                    Messenger.Default.Send<MessengerAction>(MessengerAction.RETURN_REFRESH);
                    Run_CloseCommand(true);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

    }
}
