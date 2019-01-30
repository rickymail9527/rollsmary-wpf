using RollsMary.CreditControl.CreditControlService;
using RollsMary.CreditControl.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.CreditControl.ViewModel {
    public class CreditControlNoticeViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CreditControlNoticeViewModel>(TypeKey);
        }

        private CreditControlRepository _repository = new CreditControlRepository();

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CREDITCONTROL_NOTICE;
            ModuleTitle = Lang.typeCREDITCONTROL_NOTICE_Core;

            TitleName = Lang.typeCREDITCONTROL_NOTICE_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            LoadData();
            base.Preload();
        }

        #region Binding

        private GetCreditControlNotice_ByRowIDResult _NoticeResult;
        public GetCreditControlNotice_ByRowIDResult NoticeResult {
            get { return _NoticeResult; }
            set { Set(() => NoticeResult, ref _NoticeResult, value); }
        }


        private bool __IsEnableUcAgent = true;
        public bool IsEnableUcAgent { get { return __IsEnableUcAgent; } set { Set(() => IsEnableUcAgent, ref __IsEnableUcAgent, value); } }

        private string _AgentCodeIn;
        public string AgentCodeIn { get { return _AgentCodeIn; } set { Set(() => AgentCodeIn, ref _AgentCodeIn, value); } }
        #endregion

        #region Command

        public override bool Before_SaveCommand() {
            //if (string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn)) {
            //    ShowMessage(DialogType.Caution, Lang.global_msgMissData);
            //    return false;
            //}
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        public override void Run_DelCommand() {
            DelData();
            base.Run_DelCommand();
        }

        #endregion

        #region Function
        private async void LoadData() {
            switch (PageActionType) {
                case ActionType.INSERT:
                    NoticeResult = new GetCreditControlNotice_ByRowIDResult() {
                        RowID = -1,
                        wDate = DateTime.Now.Date,
                        wCompNo = LoginInfo.wCompNo,
                        wCageCodeIn = LoginInfo.wCageCodeIn,
                        wCurDateTime = Share.Utils.Now,
                        wUpdDt = Share.Utils.Now,
                        wShift = (LoginInfo.wInputShift ?? "").FirstOrDefault(),
                        wPeriodCodeIn = LoginInfo.wPeriodCodeIn,
                        wTitle = string.Empty,
                        wTelNo = string.Empty,
                        wCreditAmt = 0,
                        wCreditDate = Share.Utils.Now,
                        wIOUOutstanding = 0,
                        wIOUOutstandingExpire = 0,
                        wLastExpireDay = 0,
                        wPenalty = 0,
                        wResponse = string.Empty,
                        wSolution = string.Empty,
                        wCenterRemark = string.Empty,
                        wCEORemark = string.Empty,
                        wLastReturnDate = Share.Utils.Now,
                        wLastReturnAmt = 0

                    };
                    if (!string.IsNullOrEmpty(ParamIn.bAgentCodeIn)) {
                        AgentCodeIn = ParamIn.bAgentCodeIn;
                    }

                    LoadNoteiceData();
                    Set_CommandEnable(CommandLst.DelCommand, false);
                    break;
                case ActionType.EDIT:
                    GetCreditControlNotice_ByRowIDRp _u = await _repository.GetCreditControlNotice_ByRowIDAsync(new CreditControlService.GetByRowIdRt() { RowID = (ParamIn == null) ? -1 : ParamIn.bRowID });
                    IsEnableUcAgent = false;
                    if (_u.wRecordCount > 0) {
                        NoticeResult = _u.wLst;
                        NoticeResult.wLastReturnAmt = decimal.Round(NoticeResult.wLastReturnAmt, 2, MidpointRounding.AwayFromZero);
                        AgentCodeIn = ParamIn.bAgentCodeIn;

                        LoadNoteiceData();
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgNoRecord);
                        Run_CloseCommand();
                    }
                    break;
            }
        }

        private async void LoadNoteiceData() {
            if (PageActionType == ActionType.INSERT) {
                //Get Last Record for Ref
                GetCreditControlNoticeDataRp _u = await _repository.GetCreditControlNoticeDataAsync(new GetCreditControlNoticeDataRt() { pAgentCodeIn = AgentCodeIn });

                if (_u.wRecordCount > 0) {
                    GetCreditControlNoticeDataResult _tmpResult = _u.wLst.FirstOrDefault();

                    NoticeResult.wIOUOutstanding = _tmpResult.wIOUOutStanding ?? 0;
                    NoticeResult.wIOUOutstandingExpire = _tmpResult.wIOUOutStandingExpire ?? 0;

                    NoticeResult.wLastExpireDay = _tmpResult.wLastExpireDay ?? 0;
                    NoticeResult.wLastReturnAmt = _tmpResult.wLastReturnAmt ?? 0;
                    NoticeResult.wLastReturnDate = _tmpResult.wLastReturnDate ?? DateTime.Now;
                    NoticeResult.wPenalty = _tmpResult.wPenalty;
                    NoticeResult.wTelNo = _tmpResult.wTel;
                    NoticeResult.wResponse = _tmpResult.wResponse;
                    NoticeResult.wSolution = _tmpResult.wSolution;

                    var _creaditAmt = String.Format(Lang.CreditControlNoticeCreditAmtValFormat, (
                            (_tmpResult.wCapitalAmt ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT),
                            Lang.tenk,
                            (((_tmpResult.wCreditAmt ?? 0) - (_tmpResult.wCapitalAmt ?? 0)) / 10000).ToString(ConstantString.STR_AMT_FORMAT),
                            Lang.wCreditLimt,
                            (_tmpResult.wCreditDate ?? DateTime.UtcNow.AddHours(8)).ToString("yyyy-MM-dd"),
                            Lang.wCapitalAmt
                        );

                    NoticeResult.wNotice = "<>" +
                        Environment.NewLine + Lang.global_txtAgent + ": " + _tmpResult.wAgentCode + " " + _tmpResult.wAgentCName +
                        Environment.NewLine + " (" + _tmpResult.wTel + ")" +
                        Environment.NewLine + Lang.txtArea + ": " + _tmpResult.wProvince +
                        Environment.NewLine + Lang.wCreditLimt + ": " + _creaditAmt +
                        //Environment.NewLine + Lang.wCreditLimt + ": " + ((_tmpResult.wCreditAmt ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT) + Lang.tenk + " (" + (_tmpResult.wCreditDate ?? DateTime.UtcNow.AddHours(8)).ToString("yyyy-MM-dd") + ")" +
                        Environment.NewLine + Lang.global_txtCredited + ": " + ((_tmpResult.wIOUOutStanding ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT) + Lang.tenk +
                            " (" + Lang.global_txtExpired + ((_tmpResult.wIOUOutStandingExpire ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT) + Lang.tenk + ")" +
                        Environment.NewLine +
                        Environment.NewLine + Lang.wLstOverDueDay + ": " + _tmpResult.wLastExpireDay.ToString() + Lang.txtday +
                            " (" + Lang.txtInterest + ": " + ((_tmpResult.wPenalty) / 10000).ToString(ConstantString.STR_AMT_FORMAT) + Lang.tenk + ")" +
                        Environment.NewLine + Lang.wLastReturnAmt + ": (" + (_tmpResult.wLastReturnDate ?? DateTime.UtcNow.AddHours(8)).ToString("yyyy-MM-dd") + ") " + ((_tmpResult.wLastReturnAmt ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_SHORT) + Lang.tenk +
                        Environment.NewLine +
                        Environment.NewLine + Lang.wSolution + ": <" + _tmpResult.wSolution + ">" +
                        Environment.NewLine + Lang.txtNewResponseOnResponse + ": <" + _tmpResult.wResponse + ">" +
                        Environment.NewLine +
                        Environment.NewLine + Lang.wCenterRemark + ": <>" +
                        Environment.NewLine +
                        Environment.NewLine + Lang.wCEORemark + ": <>";

                }

            }
        }

        private void SaveData() {

            NoticeResult.wUpdBy = base.UpdateUserRid ?? 0;
            NoticeResult.wAgentCodeIn = AgentCodeIn;

            SetCreditControlNoticeRp _rtn = _repository.SetCreditControlNotice(new SetCreditControlNoticeRt() {
                bActionType = PageActionType.HasFlag(ActionType.INSERT) ? 'I' : 'U'
                ,
                bMainCompNo = LoginInfo.wCompMainNo
                ,
                pLst = new List<GetCreditControlNotice_ByRowIDResult>() { NoticeResult }.ToArray()


            });
            if (_rtn.ErrCode == 0) {
                ParamOut = new ModelBase() { bAgentCodeIn = NoticeResult.wAgentCodeIn };
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                Run_CloseCommand(PopupResultType.Success);
            } else {
                ShowMessage(DialogType.Error, string.Format("{0}({1})", Lang.global_msgFail, _rtn.ErrCode) + "\n" + _rtn.msg);
            }
        }

        private void DelData() {

            NoticeResult.wUpdBy = base.UpdateUserRid ?? 0;
            NoticeResult.wAgentCodeIn = AgentCodeIn;

            SetCreditControlNoticeRp _rtn = _repository.SetCreditControlNotice(new SetCreditControlNoticeRt() {
                bActionType = 'D',
                bMainCompNo = LoginInfo.wCompMainNo,
                pLst = new List<GetCreditControlNotice_ByRowIDResult>() { NoticeResult }.ToArray()


            });
            if (_rtn.ErrCode == 0) {
                ParamOut = new ModelBase() { bAgentCodeIn = NoticeResult.wAgentCodeIn };
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                Run_CloseCommand(PopupResultType.Success);
            } else {
                ShowMessage(DialogType.Error, string.Format("{0}({1})", Lang.global_msgFail, _rtn.ErrCode) + "\n" + _rtn.msg);
            }
        }


        #endregion


    }

}