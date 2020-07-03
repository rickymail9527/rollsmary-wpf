using RollsMary.Base.ViewModel.UserControls;
using RollsMary.EMI.EMIService;
using RollsMary.EMI.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper.Converters;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;

namespace RollsMary.EMI.ViewModel {
    public class UsrDepositWithdrawRequestDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucUserVM != null) {
                __ucUserVM.PropertyChanged -= __ucUserVM_PropertyChanged;
                __ucUserVM.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UsrDepositWithdrawRequestDtlViewModel>(TypeKey);
        }

        private EMIRepository __repository = new EMIRepository();

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.USRDEPOWITHREQDTL;
            ModuleTitle = Lang.USRDEPOWITHREQDTL;
            TitleName = Lang.USRDEPOWITHREQDTL;
            base.Set_ViewModel();
        }
        public override void Preload() {

            if (ParamIn != null) {
                DepositWithdrawRequest = new GetUsrDepositWithdrawRequest_ByRowIDResult();
                if (ParamIn.bActionType == ActionType.INSERT) {

                } else if (ParamIn.bActionType == ActionType.UPDATE) {

                }

            }
            foreach (CommandLst command in Enum.GetValues(typeof(CommandLst))) {
                Set_CommandEnable(command, true, false);
            }
            if (ParamIn != null && ParamIn.bActionType == ActionType.INSERT) {
                Set_CommandEnable(CommandLst.DelCommand, false);
                Set_CommandEnable(CommandLst.PrintCommand, false);
            } else {
                Set_CommandEnable(CommandLst.DelCommand, true);
                UcUserVM.wIsEnabled = false;
            }

            if (LoginInfo.wLineGrp == "")
                wRateEnable = false;

            LoadData();
            base.Preload();
        }

        private GetUsrDepositWithdrawRequest_ByRowIDResult __DepositWithdrawRequest;
        public GetUsrDepositWithdrawRequest_ByRowIDResult DepositWithdrawRequest {
            get { return __DepositWithdrawRequest; }
            set {
                Set(() => DepositWithdrawRequest, ref __DepositWithdrawRequest, value);
            }
        }

        private UcUserViewModel __ucUserVM;

        public UcUserViewModel UcUserVM {
            get {
                if (__ucUserVM == null) {
                    __ucUserVM = new UcUserViewModel();
                    __ucUserVM.PropertyChanged += __ucUserVM_PropertyChanged;
                }
                return __ucUserVM;
            }
        }

        void __ucUserVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {

            if (e.PropertyName == "UsrData") {

            }
        }

        void __ucAmountVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {


        }

        private UcAmountViewModel __ucAmountVM;

        public UcAmountViewModel UcAmountVM {
            get {
                if (__ucAmountVM == null) {
                    __ucAmountVM = new UcAmountViewModel();
                    __ucAmountVM.PropertyChanged += __ucAmountVM_PropertyChanged;
                }
                return __ucAmountVM;
            }
        }



        private bool __wRateEnable;
        public bool wRateEnable {
            get { return __wRateEnable; }
            set { Set(() => wRateEnable, ref __wRateEnable, value); }
        }


        //Command Function
        //Just override the command which you use.
        public override void Run_ResetCommand() {
            base.Run_ResetCommand();
        }

        public override void Run_DelCommand() {
            Del();
            base.Run_DelCommand();
        }

        public override bool Before_SaveCommand() {
            var _data = DepositWithdrawRequest;

            return DoValidation(new Dictionary<string, bool> {
                { Lang.global_msgInfoAgentRequired, UcUserVM.UsrData == null },
                { Lang.global_msgMissData, String.IsNullOrEmpty(DepositWithdrawRequest.wTranType) },
                { Lang.global_msgErrCannotBeNegativeOrZero, UcAmountVM.wAmount <= 0 },
            });

        }
        public override bool Before_SavePrintCommand() {
            return Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            Save();
        }

        public override void Run_CloseCommand(PopupResultType pResult) {
            base.Run_CloseCommand(pResult);
        }

        private async void Del() {
            SetUsrDepositWithdrawRequestRt _rt = new SetUsrDepositWithdrawRequestRt();
            _rt.bActionType = 'D';

            var _tmp = new List<GetUsrDepositWithdrawRequest_ByRowIDResult>();
            _tmp.Add(DepositWithdrawRequest);

            _rt.bMainCompNo = LoginInfo.wCompMainNo;
            _rt.pData = _tmp.ToArray();
            var _rtn = await __repository.SetUsrDepositWithdrawRequestAsync(_rt);
            if (_rtn.msg == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                base.Run_CloseCommand();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn);
            }
        }


        private async void Save() {
            SetUsrDepositWithdrawRequestRt _rt = new SetUsrDepositWithdrawRequestRt();
            _rt.bActionType = ParamIn.bActionType == ActionType.INSERT ? 'I' : 'U';

            if (ParamIn.bActionType == ActionType.INSERT) {
                DepositWithdrawRequest.wUsrRid = UcUserVM.UsrData.RowID;
                DepositWithdrawRequest.wCompNo = LoginInfo.wCompNo;
                DepositWithdrawRequest.wCageCodeIn = LoginInfo.wCageCodeIn;
                DepositWithdrawRequest.wCounter = LoginInfo.wCounter;
                DepositWithdrawRequest.wIsVoid = 'N';
                DepositWithdrawRequest.wCurDateTime = DateTime.UtcNow.AddHours(8);
                DepositWithdrawRequest.wStatus = 'O';
            }

            DepositWithdrawRequest.wCurrCode = UcAmountVM.wCurrCode;
            DepositWithdrawRequest.wFxRate = UcAmountVM.wFxRate;
            DepositWithdrawRequest.wAmount = UcAmountVM.wAmount;
            DepositWithdrawRequest.wUpdBy = base.UpdateUserRid ?? 0;
            DepositWithdrawRequest.wUpdDt = DateTime.UtcNow.AddHours(8);

            var _tmp = new List<GetUsrDepositWithdrawRequest_ByRowIDResult>();
            _tmp.Add(DepositWithdrawRequest);

            _rt.bMainCompNo = LoginInfo.wCompMainNo;
            _rt.pData = _tmp.ToArray();
            var _rtn = await __repository.SetUsrDepositWithdrawRequestAsync(_rt);
            if (_rtn.msg == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                base.Run_CloseCommand();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn);
            }
        }

        #region Function

        private async void LoadData() {
            try {
                IsBusy = true;
                GetUsrDepositWithdrawRequest_ByRowIDRp _u = await __repository.GetUsrDepositWithdrawRequest_ByRowIDAsync(new GetUsrDepositWithdrawRequest_ByRowIDRt() { pRowID = ParamIn.bRowID });
                if (_u.msg == "OK") {
                    DepositWithdrawRequest = _u.wLst;

                    if (DepositWithdrawRequest == null) {
                        DepositWithdrawRequest = new GetUsrDepositWithdrawRequest_ByRowIDResult() {
                            wCurDateTime = DateTime.UtcNow.AddHours(8),
                            wUpdDt = DateTime.UtcNow.AddHours(8),
                            wOrgDate = DateTime.UtcNow.AddHours(8),
                            wRefNo = "",
                            wRemark = ""
                        };
                    } else {
                        __ucAmountVM.wAmount = _u.wLst.wAmount;
                        __ucAmountVM.wCurrCode = _u.wLst.wCurrCode;
                        __ucAmountVM.wFxRate = (decimal)_u.wLst.wFxRate;

                        UcUserVM.SetUsrDataAsync(_u.wLst.wUsrRid);

                        if (DepositWithdrawRequest.wIsVoid != 'N' || DepositWithdrawRequest.wStatus == 'C') {
                            Set_CommandEnable(CommandLst.DelCommand, false);
                            Set_CommandEnable(CommandLst.SaveCommand, false);
                        }
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy = false;
            }


        }

        private string Convert_10K(decimal? pvalue) {
            return ((decimal)new Amount10kConvertor().Convert(pvalue ?? 0, null, null, null)).ToString(Share.Global.Constants.ConstantString.STR_AMT_FORMAT);
        }

        #endregion

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            //if (pFunctionCd == "USRCAPITALDEPOWITH" && pRtnType == PopupResultType.Success) {
            //    base.Run_CloseCommand();
            //}
        }

    }
}