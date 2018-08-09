using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Marker.MarkerService;
using RollsMary.Marker.Service;
using RollsMary.Marker.View;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Marker.ViewModel {
    public class CapitalTranWithdrawViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        #region private properties
        private IMarkerRepository __repository;
        private bool __isRefNoAutoGen;
        #endregion

        //Constructor
        public CapitalTranWithdrawViewModel(IMarkerRepository pRepository) {
            __repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CAPITALTRANWITHDRAW;
            this.TitleName = Lang.global_btnWithdraw;

            
            base.Set_ViewModel();
        }


        public override void Preload() {
            base.Preload();

            base.TitleName = Lang.global_btnWithdraw;
            if (ParamIn.bData is GetCapitalTranResult) {
                var __currentData = ParamIn.bData as GetCapitalTranResult;
                decimal _temphkd = __currentData.wAmount * __currentData.wFxRate ?? 0;

                base.TitleName = (__currentData.wType == 'M' ? Lang.txtCapitalM : "") + Lang.global_btnWithdraw;
                
                CapitalTranData = new GetCapitalTranResult() {
                    wRefNo = __currentData.wRefNo,
                    wCompNo = LoginInfo.wCompNo,
                    wCageCodeIn = LoginInfo.wCageCodeIn,
                    wDate = LoginInfo.wInputDate ?? DateTime.UtcNow.AddHours(8),
                    wShift = LoginInfo.wInputShift[0],
                    wOrgDate = __currentData.wOrgDate,
                    wDepositor = __currentData.wDepositor,
                    wAgentCodeIn = __currentData.wAgentCodeIn,
                    wChipCode = __currentData.wChipCode,
                    wTranType = "CR",
                    wType = __currentData.wType,
                    wRemark = "",
                    wStatus = 'C',
                    wCurDateTime = DateTime.UtcNow.AddHours(8),
                    wAmount_ToNew = __currentData.wAmount_ToNew ?? 0,
                    wAmount_ToNewHKD = __currentData.wAmount_ToNewHKD ?? 0,
                    wAmount = __currentData.wAmount,
                    wAmountHKD = _temphkd,
                    wTotSetAmtHKD = __currentData.wTotSetAmtHKD,
                    wTotSetAmt = __currentData.wTotSetAmt,
                    wGrpTotAmt = 0,
                    wPrtPage = 0,
                    wPrtRow = 0,
                    wIsInternal = 'N',
                    wIsInterest = 'N',
                    wInterestYearMth = "N",
                    wIsVoid = 'N',
                    wPeriodCodeIn = LoginInfo.wPeriodCodeIn,
                    wDayIssueInterest = __currentData.wDayIssueInterest,
                    wRate = __currentData.wRate,
                    wIsIncludeCredit = __currentData.wIsIncludeCredit,
                    wCurrCode = __currentData.wCurrCode,
                    wFxRate = __currentData.wFxRate
                };

                if (__currentData.wType == 'M' || __currentData.wType == 'H') {
                    UcAmoutVM.wAmount = CapitalTranData.wAmount = __currentData.wAmount;
                    UcAmoutVM.wFxRate = __currentData.wFxRate??0;
                    //ucAmount.numAmount.Maximum = Convert.ToDouble(__currentData.wAmount) / 10000;
                    //numDayIssueInterest.IsEnabled = false; //Coding #760SUNCITY要求

                }
                else if (__currentData.wType == 'B') {

                }
            }
            if (CapitalTranData == null) CapitalTranData = new GetCapitalTranResult();


            if (CapitalTranData.wType == 'M')
                __isRefNoAutoGen = IsNewRefNoReadOnly = Utils.GetLoginInfoCtrlParam("IS_AUTOGEN_CAPITALM_REFNO") == "Y";
            else if (CapitalTranData.wType == 'H')
                __isRefNoAutoGen = IsNewRefNoReadOnly = Utils.GetLoginInfoCtrlParam("IS_AUTOGEN_CAPITALH_REFNO") == "Y";
        }

        #region Data Binding
        private GetCapitalTranResult __CapitalTranData;
        public GetCapitalTranResult CapitalTranData { get { return __CapitalTranData; } set { Set(() => CapitalTranData, ref __CapitalTranData, value); } }

        private UcAmountViewModel _ucAmoutVM;
        public UcAmountViewModel UcAmoutVM {
            get {
                if (_ucAmoutVM == null) {
                    _ucAmoutVM = new UcAmountViewModel() { VisCurrCode = System.Windows.Visibility.Collapsed };
                    
                }
                return _ucAmoutVM;
            }
        }
        //tbNewRefNo
        private bool __isNewRefNoReadOnly;
        public bool IsNewRefNoReadOnly { get { return __isNewRefNoReadOnly; } set { Set(() => IsNewRefNoReadOnly, ref __isNewRefNoReadOnly, value); } }
        #endregion

        #region ICommand
        private RelayCommand<string> __NewRefNo_LostFocusCommand;
        public RelayCommand<string> NewRefNo_LostFocusCommand {
            get {
                if (__NewRefNo_LostFocusCommand == null) {
                    __NewRefNo_LostFocusCommand = new RelayCommand<string>((obj) => NewRefNo_LostFocus(obj));
                }
                return __NewRefNo_LostFocusCommand;
            }
        }
        #endregion

        #region Function
        private async void NewRefNo_LostFocus(string refno) {
            if (CapitalTranData != null && !String.IsNullOrWhiteSpace(refno) && (CapitalTranData.wType == 'M' || CapitalTranData.wType == 'H')) {
                 System.Text.RegularExpressions.Regex r = new System.Text.RegularExpressions.Regex("^[a-zA-Z0-9]*$");
                 if (r.IsMatch(refno)) {
                     IsBusy = true;
                     try {
                         GetCapitalTranWithSameRefNoRp _a = await __repository.GetCapitalTranWithSameRefNo(refno, CapitalTranData.RowID);
                         if (_a.msg == "OK" && _a.wRecordCount > 0) {
                             ShowMessage(DialogType.Information, Lang.txtMsgInfoSameRefNo);
                             //AcsUtils.SetHelpMsg(MessageType.Warning, Lang.msgInfoSameRefNo, this);
                             CapitalTranData.wNewRefNo = "";
                         }
                     }
                     finally {
                         IsBusy = false;
                     }
                 }
                
            }
        }
        public override void Run_SaveCommand() {
            base.Run_SaveCommand();
            SaveData();
        }

        public override bool Before_SaveCommand() {
            CapitalTranData.wAmount = UcAmoutVM.wAmount;
            CapitalTranData.wAmountHKD = UcAmoutVM.wAmountHKD;
            CapitalTranData.wFxRate = UcAmoutVM.wFxRate;
            //CapitalTranData.wUpdBy = LoginInfo.wUserRid;
            //CapitalTranData.wUpdDt = DateTime.UtcNow.AddHours(8);
            
            if (UcAmoutVM.wAmount == 0) {
                ShowMessage(DialogType.Information, Lang.global_msgMissData);
                return false;
                //AcsUtils.SetHelpMsg(MessageType.Error, Lang.msgErrAmountSmallerThanZero);
            }
            else if ((CapitalTranData.wType == 'M' || CapitalTranData.wType == 'H') && (!__isRefNoAutoGen) && string.IsNullOrEmpty(CapitalTranData.wNewRefNo)) {
                return false;
                //AcsUtils.SetHelpMsg(MessageType.Error, Lang.msgErrNewRefNoRequired);
            }
            //else if ((CapitalTranData.wType == 'M' || CapitalTranData.wType == 'H') && !((!__isRefNoAutoGen) && string.IsNullOrEmpty(tbNewRefNo.Text.Trim())) &&
            //            (ucAmount.numAmount.Value != _maxCashChip) && ddsSameRefNo.IsLoadingData) {
            //    //AcsUtils.SetHelpMsg(MessageType.Information, Lang.msgInfoPlsWaitForChecking);
            //}
            else if ((CapitalTranData.wType == 'M' && (CapitalTranData.wDayIssueInterest == 0 || CapitalTranData.wDayIssueInterest == null))) {
                return false;
                //AcsUtils.SetHelpMsg(MessageType.Information, Lang.msgErrDayIssueMissing, this);
            }

            if (CapitalTranData.wCompNo != LoginInfo.wCompNo || (CapitalTranData.wCurrCode != LoginInfo.wCurrCode && LoginInfo.wIsMultCurrCode != "Y")) {
                ShowMessage(DialogType.Information, Lang.txtMsgInfoCannotEditOtherCompanyData);
                if (IsPopup) {
                    PopupClose(true);
                } else {
                    
                }
                return false;
            }
            return base.Before_SaveCommand();
        }

        private async void SaveData() {
            //TODO
        }

        #endregion
    }
}
