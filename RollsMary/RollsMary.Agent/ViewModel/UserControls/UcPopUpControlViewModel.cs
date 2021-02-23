using DevExpress.Xpf.Grid;
using GalaSoft.MvvmLight.CommandWpf;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.Model;
using RollsMary.Base.Model;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper.Converters;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;

namespace RollsMary.Agent.ViewModel.UserControls {
    public class UcPopUpControlViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcPopUpControlViewModel>(TypeKey);
        }

        public RelayCommand<object> PopPageCommand { get; private set; }
        public UcPopUpControlViewModel() {

            PopPageCommand = new RelayCommand<object>((param) => Pop_Page(param));

        }

        public UcPopUpControlObject UcPopUpControlObject = new UcPopUpControlObject();

        public virtual void Pop_Page(object pValue) {
            UcPopUpControlObject.pPage = (pValue as object[])[0].ToString();
            UcPopUpControlObject.pValue = (pValue as object[]).Count() > 1 ? (pValue as object[])[1].ToString() : "";
            UcPopUpControlObject.pRecord = (pValue as object[]).Count() > 2 ? (pValue as object[])[2] : null;
        }


        private Share.Helper.Converters.Amount10kConvertor __converter_10K = new Share.Helper.Converters.Amount10kConvertor();
        private Share.Helper.Converters.ProperDecimalConverter __decConverter = new Share.Helper.Converters.ProperDecimalConverter();
        public void PopUp_page(UcPopUpControlObject pValueObj) {
            #region Define GridViewColumn

            var _GridView = new GridView();

            // Template
            //裏面綁定的是wAgentCode_Display
            GridViewColumn _Col_wAgentCode = new GridViewColumn { Header = Lang.global_txtAgent, CellTemplate = Application.Current.FindResource("Template_AgentCode") as DataTemplate };
            //裏面綁定的是wAgentCode_Display,  但wAgentCodeIn參數為 wAgentCodeIn_Display
            GridViewColumn _Col_wAgentCodeIn_Display = new GridViewColumn { Header = Lang.global_txtAgent, CellTemplate = Application.Current.FindResource("Template_AgentCodeIn_Display") as DataTemplate };
            //裏面綁定的是wAgentCode
            GridViewColumn _Col_wAgentCode_wAgentCode = new GridViewColumn { Header = Lang.global_txtAgent, CellTemplate = Application.Current.FindResource("Template_AgentCode_wAgentCode") as DataTemplate };
            GridViewColumn _Col_wDnAgentCode_wAgentCode = new GridViewColumn { Header = Lang.txtUnderAgent + Lang.global_txtAgent, CellTemplate = Application.Current.FindResource("Template_DnAgentCode") as DataTemplate };
            GridViewColumn _Col_wRefNo = new GridViewColumn { Header = Lang.wRefNo, CellTemplate = Application.Current.FindResource("Template_IOURefNo") as DataTemplate };
            GridViewColumn _Col_wRemark = new GridViewColumn { Header = Lang.wRemark, CellTemplate = Application.Current.FindResource("Template_Remark") as DataTemplate };
            GridViewColumn _Col_wResponse = new GridViewColumn { Header = Lang.wResponse, CellTemplate = Application.Current.FindResource("Template_Remark") as DataTemplate };

            // Text
            GridViewColumn _Col_wCompName = new GridViewColumn { Header = Lang.wComp, DisplayMemberBinding = new Binding("wCompName") };
            GridViewColumn _Col_wCompCName = new GridViewColumn { Header = Lang.wComp, DisplayMemberBinding = new Binding("wCompCName") };
            GridViewColumn _Col_wCageCName = new GridViewColumn { Header = Lang.wComp, DisplayMemberBinding = new Binding("wCageCName") };
            GridViewColumn _Col_wAgentCName = new GridViewColumn { Header = Lang.global_txtCName, DisplayMemberBinding = new Binding("wAgentCName") };
            GridViewColumn _Col_wDnAgentCName = new GridViewColumn { Header = Lang.global_txtCName, DisplayMemberBinding = new Binding("wDnAgentCName") };
            GridViewColumn _Col_wBorrower = new GridViewColumn { Header = Lang.global_txtBorrower, DisplayMemberBinding = new Binding("wBorrower") };
            GridViewColumn _Col_wRealCustName = new GridViewColumn { Header = Lang.txtHasRealCustName, DisplayMemberBinding = new Binding("wRealCustName") };
            GridViewColumn _Col_wCreditDay = new GridViewColumn { Header = Lang.txtNumOfDay, DisplayMemberBinding = new Binding("wCreditDay") };
            GridViewColumn _Col_wDaysPassed = new GridViewColumn { Header = Lang.wDaysPassed, DisplayMemberBinding = new Binding("wDaysPassed") };


            DataTemplate _dt = new DataTemplate();
            FrameworkElementFactory factory = new FrameworkElementFactory(typeof(TextBlock));
            factory.SetBinding(TextBlock.TextProperty, new Binding("wDaysLeft"));//the second parameter should be bind
            factory.SetValue(TextBlock.ForegroundProperty, new Binding("wDaysLeft") { Converter = new SmallerRedElseGreenConverter(), ConverterParameter = 0 });
            _dt.VisualTree = factory;
            GridViewColumn _Col_wDaysLeft = new GridViewColumn { Header = Lang.wDaysLeft, CellTemplate = _dt };

            GridViewColumn _Col_wUpdBy = new GridViewColumn { Header = Lang.wUpdBy, DisplayMemberBinding = new Binding("wUpdBy") };
            GridViewColumn _Col_wUpdByCName = new GridViewColumn { Header = Lang.wUpdBy, DisplayMemberBinding = new Binding("wUpdByCName") };
            GridViewColumn _Col_wUpdCName = new GridViewColumn { Header = Lang.wUpdBy, DisplayMemberBinding = new Binding("wUpdCName") };
            GridViewColumn _Col_wRefNo_Text = new GridViewColumn { Header = Lang.wRefNo, DisplayMemberBinding = new Binding("wRefNo") };
            GridViewColumn _Col_wDayIssueInterest = new GridViewColumn { Header = Lang.txtIssueInterestDate, DisplayMemberBinding = new Binding("wDayIssueInterest") };
            GridViewColumn _Col_iouAgentCode = new GridViewColumn { Header = Lang.txtiouAgentCode, DisplayMemberBinding = new Binding("wAgentCode_Display") };
            GridViewColumn _Col_iouAgentName = new GridViewColumn { Header = Lang.txtiouAgentName, DisplayMemberBinding = new Binding("wAgentCName") };
            GridViewColumn _Col_wSite = new GridViewColumn { Header = Lang.txtArea, DisplayMemberBinding = new Binding("wSite") };
            GridViewColumn _Col_wFreezeAgentCode = new GridViewColumn { Header = Lang.global_txtAgent, DisplayMemberBinding = new Binding("wFreezeAgentCode") };
            GridViewColumn _Col_wFreezeAgentCName = new GridViewColumn { Header = Lang.global_txtCName, DisplayMemberBinding = new Binding("wFreezeAgentCName") };
            GridViewColumn _Col_wDepositor = new GridViewColumn { Header = Lang.wDepositor, DisplayMemberBinding = new Binding("wDepositor") };
            GridViewColumn _Col_wCustName = new GridViewColumn { Header = Lang.wCustName, DisplayMemberBinding = new Binding("wCustName") };
            GridViewColumn _Col_wVoucherNo = new GridViewColumn { Header = Lang.wVoucherNo, DisplayMemberBinding = new Binding("wVoucherNo") };
            GridViewColumn _Col_wRoomNo = new GridViewColumn { Header = Lang.wRoomNo, DisplayMemberBinding = new Binding("wRoomNo") };
            GridViewColumn _Col_wExpTypeCode = new GridViewColumn { Header = Lang.wExpTypeCode, DisplayMemberBinding = new Binding("wExpTypeCode") };
            GridViewColumn _Col_wExpDesc = new GridViewColumn { Header = Lang.wExpDesc, DisplayMemberBinding = new Binding("wExpDesc") };
            GridViewColumn _Col_wUnit = new GridViewColumn { Header = Lang.wUnit, DisplayMemberBinding = new Binding("wUnit") };
            GridViewColumn _Col_wRoomCfmCode = new GridViewColumn { Header = Lang.wRoomCfmCode, DisplayMemberBinding = new Binding("wRoomCfmCode") };
            GridViewColumn _Col_wChipCode = new GridViewColumn { Header = Lang.global_txtChip, DisplayMemberBinding = new Binding("wChipCode") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.ChipCodeOptLst.Options } };
            GridViewColumn _Col_wYearMth = new GridViewColumn { Header = Lang.txtYearMth, DisplayMemberBinding = new Binding("wYearMth") };
            GridViewColumn _Col_wSettleAmt_CurMthEnd_Inst = new GridViewColumn { Header = Lang.txtCurrentSettleAmt_MthEnd_Inst, DisplayMemberBinding = new Binding("wSettleAmt_CurMthEnd_Inst") { Converter = new ProperDecimalConverter(), ConverterParameter = "N2" } };
            GridViewColumn _Col_wExpirePeriod = new GridViewColumn { Header = Lang.wExpirePeriod, DisplayMemberBinding = new Binding("wExpirePeriod") };
            GridViewColumn _Col_wRemark_Instant = new GridViewColumn { Header = Lang.txtMthEndInstantDtl, DisplayMemberBinding = new Binding("wRemark_Instant") };
            GridViewColumn _Col_txtAmount = new GridViewColumn { Header = Lang.wAmount, DisplayMemberBinding = new Binding("wAmount") { Converter = new ProperDecimalConverter(), ConverterParameter = "N2" } };
            GridViewColumn _Col_txtOutstandAmt = new GridViewColumn { Header = Lang.txtOutstandAmt, DisplayMemberBinding = new Binding("wOutstandAmt") { Converter = new ProperDecimalConverter(), ConverterParameter = "N2" } };
            GridViewColumn _Col_wRollTypeCodeCName = new GridViewColumn { Header = Lang.txtRollTypeCode, DisplayMemberBinding = new Binding("wRollTypeCodeCName") };

            //DateTime
            GridViewColumn _Col_wCheckOutDateTime = new GridViewColumn { Header = Lang.txtIOUTime, DisplayMemberBinding = new Binding("wCheckOutDateTime") { StringFormat = ConstantString.STR_DATETIME } };
            GridViewColumn _Col_wUpdDt = new GridViewColumn { Header = Lang.wUpdDt, DisplayMemberBinding = new Binding("wUpdDt") { StringFormat = ConstantString.STR_DATETIME } };
            GridViewColumn _Col_wInterestDate = new GridViewColumn { Header = Lang.wInterestDateTime, DisplayMemberBinding = new Binding("wInterestDate") { StringFormat = ConstantString.STR_DATE } };
            GridViewColumn _Col_SettlementDate = new GridViewColumn { Header = Lang.txtSettlementDate, DisplayMemberBinding = new Binding("wCheckOutDateTime") { StringFormat = ConstantString.STR_DATETIME } };
            GridViewColumn _Col_wDate = new GridViewColumn { Header = Lang.global_txtInputDate, DisplayMemberBinding = new Binding("wDate") { StringFormat = ConstantString.STR_DATE } };
            GridViewColumn _Col_wCurDateTime = new GridViewColumn { Header = Lang.wCurDateTime, DisplayMemberBinding = new Binding("wCurDateTime") { StringFormat = ConstantString.STR_DATETIME } };
            GridViewColumn _Col_wRoomBookDt = new GridViewColumn { Header = Lang.wRoomBookDt, DisplayMemberBinding = new Binding("wRoomBookDt") { StringFormat = ConstantString.STR_DATE } };
            GridViewColumn _Col_wRoomCheckInDt = new GridViewColumn { Header = Lang.wRoomCheckInDt, DisplayMemberBinding = new Binding("wRoomCheckInDt") { StringFormat = ConstantString.STR_DATE } };
            GridViewColumn _Col_wRoomDeptDt = new GridViewColumn { Header = Lang.wRoomDeptDt, DisplayMemberBinding = new Binding("wRoomDeptDt ") { StringFormat = ConstantString.STR_DATETIME } };
            GridViewColumn _Col_wVoucherDt = new GridViewColumn { Header = Lang.wVoucherDt, DisplayMemberBinding = new Binding("wVoucherDt ") { StringFormat = ConstantString.STR_DATE } };

            // Amount
            GridViewColumn _Col_wCapitalAmt = new GridViewColumn { Header = Lang.wCapitalAmt, DisplayMemberBinding = new Binding("wCapitalAmt") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wCapitalAmtHKD = new GridViewColumn { Header = Lang.wCapitalAmtHKD, DisplayMemberBinding = new Binding("wCapitalAmtHKD") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wForeignCapitalAmt = new GridViewColumn { Header = Lang.wForeignCapitalAmt, DisplayMemberBinding = new Binding("wForeignCapitalAmt") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wCreditAmt = new GridViewColumn { Header = Lang.wCreditAmt, DisplayMemberBinding = new Binding("wCreditAmt") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wCreditAmtHKD = new GridViewColumn { Header = Lang.wCreditAmtHKD, DisplayMemberBinding = new Binding("wCreditAmtHKD") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wAmount = new GridViewColumn { Header = Lang.txtIOU10k, DisplayMemberBinding = new Binding("wAmount") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wPendingAmount = new GridViewColumn { Header = Lang.wPendingAmount, DisplayMemberBinding = new Binding("wOutstanding") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wOutstanding = new GridViewColumn { Header = Lang.wPendingAmount, DisplayMemberBinding = new Binding("wOutstanding") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wOutstanding_TextAmt = new GridViewColumn { Header = Lang.global_txtAmount10k, DisplayMemberBinding = new Binding("wOutstanding") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wRealDeduction = new GridViewColumn { Header = Lang.wDeduct_10K, DisplayMemberBinding = new Binding("wRealDeduction") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wRealOutStanding = new GridViewColumn { Header = Lang.wRealOutStanding_10K, DisplayMemberBinding = new Binding("wRealOutStanding") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wMthInterestAmt = new GridViewColumn { Header = Lang.wMthInterestAmt, DisplayMemberBinding = new Binding("wAmount") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wFreezeAmt = new GridViewColumn { Header = Lang.wFreezeAmt, DisplayMemberBinding = new Binding("wOutstanding") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wConfrimInterestAmount = new GridViewColumn { Header = Lang.txtInterest, DisplayMemberBinding = new Binding("wConfrimInterestAmount") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wConfrimPoint = new GridViewColumn { Header = Lang.wConfirmPoint, DisplayMemberBinding = new Binding("wConfrimPoint") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wRollingAmt = new GridViewColumn { Header = Lang.wRollingAmt, DisplayMemberBinding = new Binding("wRollingAmt") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wCashChip = new GridViewColumn { Header = Lang.wCashChip_Tenk, DisplayMemberBinding = new Binding("wCashChip") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wGrpTotAmt_Cash = new GridViewColumn { Header = Lang.wCashChip_ToNew_Tenk, DisplayMemberBinding = new Binding("wGrpTotAmt_Cash") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wNNChip = new GridViewColumn { Header = Lang.wNNChip10k, DisplayMemberBinding = new Binding("wNNChip") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wTotalAmount = new GridViewColumn { Header = Lang.wTotalAmount10k, DisplayMemberBinding = new Binding("wTotalAmount") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wAmount_CashChip = new GridViewColumn { Header = Lang.wCashChip_Tenk, DisplayMemberBinding = new Binding("wAmount") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wGrpTotAmt = new GridViewColumn { Header = Lang.wTotalAmount10k, DisplayMemberBinding = new Binding("wGrpTotAmt") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wAmount_Total = new GridViewColumn { Header = Lang.wSumAmount, DisplayMemberBinding = new Binding("wAmount") { StringFormat = ConstantString.STR_AMT_FORMAT } };
            GridViewColumn _Col_wAmountHKD_Total = new GridViewColumn { Header = Lang.wSumAmountHKD, DisplayMemberBinding = new Binding("wAmountHKD") { StringFormat = ConstantString.STR_AMT_FORMAT } };
            GridViewColumn _Col_wRoomExpAmt = new GridViewColumn { Header = Lang.wRoomExpAmt, DisplayMemberBinding = new Binding("wRoomExpAmt") { StringFormat = ConstantString.STR_AMT_FORMAT } };
            GridViewColumn _Col_wPrice = new GridViewColumn { Header = Lang.wPrice, DisplayMemberBinding = new Binding("wPrice") { StringFormat = ConstantString.STR_AMT_FORMAT } };
            GridViewColumn _Col_wCashRollS = new GridViewColumn { Header = Lang.wCashRollS_10k, DisplayMemberBinding = new Binding("wCashRollS") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wCashRollC = new GridViewColumn { Header = Lang.wCashRollC_10k, DisplayMemberBinding = new Binding("wCashRollC") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wIOURoll = new GridViewColumn { Header = Lang.wIOURoll_10k, DisplayMemberBinding = new Binding("wIOURoll") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wCIOURoll = new GridViewColumn { Header = Lang.wCIOURoll_10k, DisplayMemberBinding = new Binding("wCIOURoll") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wTotRollAmt = new GridViewColumn { Header = Lang.wTotRollAmt_10k, DisplayMemberBinding = new Binding("wTotRollAmt") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wDailyBal = new GridViewColumn { Header = Lang.wDailyBal, DisplayMemberBinding = new Binding("wDailyBal") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wMthBal = new GridViewColumn { Header = Lang.wMthBal, DisplayMemberBinding = new Binding("wMthBal") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wCageDailyBal = new GridViewColumn { Header = Lang.wCageDailyBal, DisplayMemberBinding = new Binding("wCageDailyBal") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wCageMthBal = new GridViewColumn { Header = Lang.wCageMthBal, DisplayMemberBinding = new Binding("wCageMthBal") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wPendingAmount_wPendingAmount = new GridViewColumn { Header = Lang.wPendingAmount, DisplayMemberBinding = new Binding("wPendingAmount") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wOutstandAmt = new GridViewColumn { Header = Lang.wPendingAmount, DisplayMemberBinding = new Binding("wOutstandAmt") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wOutstandAmtHKD = new GridViewColumn { Header = Lang.wOutstandAmountHKD, DisplayMemberBinding = new Binding("wOutstandAmtHKD") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };

            GridViewColumn _Col_wMthInterestAmt_V2 = new GridViewColumn { Header = Lang.wMthInterestAmt, DisplayMemberBinding = new Binding("wMthInterestAmt") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wOutstanding_V2 = new GridViewColumn { Header = Lang.wPendingAmount, DisplayMemberBinding = new Binding("wOutstanding_Sum") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wRealOutStanding_V2 = new GridViewColumn { Header = Lang.wRealOutStanding_10K, DisplayMemberBinding = new Binding("wRealOutstanding_Sum") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };

            GridViewColumn _Col_wOutstanding_V2_OD = new GridViewColumn { Header = Lang.wPendingAmount, DisplayMemberBinding = new Binding("wOutstanding_OD_Sum") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wRealOutStanding_V2_OD = new GridViewColumn { Header = Lang.wRealOutStanding_10K, DisplayMemberBinding = new Binding("wRealOutstanding_OD_Sum") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };

            GridViewColumn _Col_wOutstanding_V2_NS = new GridViewColumn { Header = Lang.wPendingAmount, DisplayMemberBinding = new Binding("wOutstanding_NSettle") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wOutstanding_V2_Store = new GridViewColumn { Header = Lang.wPendingAmount, DisplayMemberBinding = new Binding("wOutstanding_Store") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };

            GridViewColumn _Col_wHoldIOUAmount = new GridViewColumn { Header = Lang.wHoldIOUAmount_10K, DisplayMemberBinding = new Binding("wHoldIOUAmount") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wHoldIOUOutstanding = new GridViewColumn { Header = Lang.wHoldIOUOutstanding_10K, DisplayMemberBinding = new Binding("wHoldIOUOutstanding") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };

            GridViewColumn _Col_wHoldIOUAmountDiff = new GridViewColumn { Header = Lang.wHoldIOUAmountDiff_10K, DisplayMemberBinding = new Binding("wHoldIOUAmountDiff") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wHoldIOUOutstandingDiff = new GridViewColumn { Header = Lang.wHoldIOUOutstandingDiff_10K, DisplayMemberBinding = new Binding("wHoldIOUOutstandingDiff") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };

            //Type
            GridViewColumn _Col_wIOUType = new GridViewColumn { Header = Lang.global_txtTypeCode, DisplayMemberBinding = new Binding("wIOUType") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.IOUTypeLst.Options } };
            GridViewColumn _Col_wCurrCode = new GridViewColumn { Header = Lang.global_txtCurrCode, DisplayMemberBinding = new Binding("wCurrCode") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.CurrCodeLst.Options } };
            GridViewColumn _Col_wCurCode = new GridViewColumn { Header = Lang.global_txtCurrCode, DisplayMemberBinding = new Binding("wCurCode") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.CurrCodeLst.Options } };
            GridViewColumn _Col_wTranType_Chip = new GridViewColumn { Header = Lang.wType, DisplayMemberBinding = new Binding("wTranType") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.ChipTranTypeLst.Options } };
            GridViewColumn _Col_wTranType_IOU = new GridViewColumn { Header = Lang.global_txtTypeCode, DisplayMemberBinding = new Binding("wTranType") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.IOUTranTypeLst.Options_IOU } };
            GridViewColumn _Col_wMType = new GridViewColumn { Header = Lang.global_txtTypeCode, DisplayMemberBinding = new Binding("wMType") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.AgentSummaryMTypeLst.Options } };

            //集團
            GridViewColumn _Col_wBAmount = new GridViewColumn { Header = Lang.wBAmount_10k, DisplayMemberBinding = new Binding("wBAmount") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wBChip_Win = new GridViewColumn { Header = Lang.global_txtChipWin, DisplayMemberBinding = new Binding("wBChip_Win") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wBChip_Store = new GridViewColumn { Header = Lang.typeChip_StoreC, DisplayMemberBinding = new Binding("wBChip_Store") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wBAmountHKD = new GridViewColumn { Header = Lang.txtToHKD, DisplayMemberBinding = new Binding("wBAmountHKD") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wHoldChipAmt = new GridViewColumn { Header = Lang.global_txtHoldChipAmt10K, DisplayMemberBinding = new Binding("wHoldChipAmt") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wHoldChipAmtHKD = new GridViewColumn { Header = Lang.txtToHKD, DisplayMemberBinding = new Binding("wHoldChipAmtHKD") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };

            //還款方案
            GridViewColumn _Col_wIOUNonOutstandingExpire = new GridViewColumn { Header = Lang.wIOUNonOutstandingExpire, DisplayMemberBinding = new Binding("wIOUNonOutstandingExpire") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wIOUOutstandingExpire = new GridViewColumn { Header = Lang.wIOUOutstandingExpire, DisplayMemberBinding = new Binding("wIOUOutstandingExpire") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wOperationNonOutstandingExpire = new GridViewColumn { Header = Lang.wOperationNonOutstandingExpire, DisplayMemberBinding = new Binding("wOperationNonOutstandingExpire") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wOperationOutstandingExpire = new GridViewColumn { Header = Lang.wOperationOutstandingExpire, DisplayMemberBinding = new Binding("wOperationOutstandingExpire") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wForeignNonOutstandingExpire = new GridViewColumn { Header = Lang.wForeignNonOutstandingExpire, DisplayMemberBinding = new Binding("wForeignNonOutstandingExpire") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wForeignOutstandingExpire = new GridViewColumn { Header = Lang.wForeignOutstandingExpire, DisplayMemberBinding = new Binding("wForeignOutstandingExpire") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wLastContactDate = new GridViewColumn { Header = "", CellTemplate = Application.Current.FindResource("Template_PaymentSolution_Date") as DataTemplate };
            GridViewColumn _Col_wDayPassed = new GridViewColumn { Header = Lang.txtDayPassed, DisplayMemberBinding = new Binding("wDayPassed") };

            //PopCS_CA_Rolling
            GridViewColumn _Col_wRollAmt = new GridViewColumn { Header = Lang.wRollingAmt, DisplayMemberBinding = new Binding("wRolling") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wRollAmtHKD = new GridViewColumn { Header = Lang.txtToHKD, DisplayMemberBinding = new Binding("wRollingHKD") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };

            //PopCS_CA_ChipTranI
            GridViewColumn _Col_wIAmount = new GridViewColumn { Header = Lang.wCashChip_Tenk, DisplayMemberBinding = new Binding("wIAmount") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wIAmountHKD = new GridViewColumn { Header = Lang.txtToHKD, DisplayMemberBinding = new Binding("wIAmountHKD") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };

            //PopCS_CI_M_Amount
            GridViewColumn _Col_wMthInterest = new GridViewColumn { Header = Lang.wMthInterestAmt, DisplayMemberBinding = new Binding("wMthInterestAmt") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wMthInterestAmtHKD = new GridViewColumn { Header = Lang.txtToHKD, DisplayMemberBinding = new Binding("wMthInterestAmtHKD") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };

            //PopupGetAgentComm, PopupGetAgentSharePoint, PopupGetAgentNonSharePoint
            GridViewColumn _Col_wCommRate = new GridViewColumn { Header = Lang.wCommRate, DisplayMemberBinding = new Binding("wCommRate") };
            GridViewColumn _Col_wDrinkRate = new GridViewColumn { Header = Lang.wDrinkRate, DisplayMemberBinding = new Binding("wDrinkRate") };
            GridViewColumn _Col_wRollingOrg = new GridViewColumn { Header = Lang.wRolling, DisplayMemberBinding = new Binding("wRollingOrg") { StringFormat = ConstantString.STR_AMT_FORMAT } };
            GridViewColumn _Col_wCommOrg = new GridViewColumn { Header = Lang.wComm, DisplayMemberBinding = new Binding("wCommOrg") { StringFormat = ConstantString.STR_AMT_FORMAT } };
            GridViewColumn _Col_wDrinkShareOrg = new GridViewColumn { Header = Lang.wDrinkShare, DisplayMemberBinding = new Binding("wDrinkShareOrg") { StringFormat = ConstantString.STR_AMT_FORMAT } };
            GridViewColumn _Col_wDrinkNonShareOrg = new GridViewColumn { Header = Lang.wDrinkNonShare, DisplayMemberBinding = new Binding("wDrinkNonShareOrg") { StringFormat = ConstantString.STR_AMT_FORMAT } };
            GridViewColumn _Col_wDrinkGrpStr = new GridViewColumn { Header = Lang.wDrinkGrp, DisplayMemberBinding = new Binding("wDrinkGrpStr") };
            GridViewColumn _Col_wIsLocalCapitalStr = new GridViewColumn { Header = Lang.wIsLocalCapital, DisplayMemberBinding = new Binding("wIsLocalCapitalStr") };

            //罰息
            GridViewColumn _Col_wPenaltyDays = new GridViewColumn { Header = Lang.wPenaltyDay, DisplayMemberBinding = new Binding("wPenaltyDays") { Converter = new ProperDecimalConverter(), ConverterParameter = "N0" } };
            GridViewColumn _Col_wPenaltyRate = new GridViewColumn { Header = Lang.wPenaltyRate, DisplayMemberBinding = new Binding("wPenaltyRate") { Converter = new ProperDecimalConverter(), ConverterParameter = "N2" } };
            GridViewColumn _Col_wInAmt = new GridViewColumn { Header = Lang.global_txtPenaltyAmt10K, DisplayMemberBinding = new Binding("wInAmt") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wIOUPenalty = new GridViewColumn { Header = Lang.txtIOUPenaltyAmt10K, DisplayMemberBinding = new Binding("wIOUPenalty") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wPenaltyStartDate = new GridViewColumn { Header = Lang.txtPenaltyDate, DisplayMemberBinding = new Binding("wPenaltyStartDate") { StringFormat = ConstantString.STR_DATE } };
            GridViewColumn _Col_wBFRemain = new GridViewColumn { Header = Lang.txtOutstandAmt10K, DisplayMemberBinding = new Binding("wBFRemain") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wRtnAmt = new GridViewColumn { Header = Lang.txtRtnAmt10K, DisplayMemberBinding = new Binding("wRtnAmt") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wRtnDate = new GridViewColumn { Header = Lang.wRtnDate, DisplayMemberBinding = new Binding("wRtnDate") { StringFormat = ConstantString.STR_DATE } };
            GridViewColumn _Col_txtwRemainPenalty = new GridViewColumn { Header = Lang.wRemainPenalty, DisplayMemberBinding = new Binding("wOutstandAmt") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wIOUPenalty_CH_ExpiryDate = new GridViewColumn {Header = Lang.wIOUPenalty_CH_ExpiryDate,DisplayMemberBinding = new Binding("wIOUPenalty_CH_ExpiryDate") { StringFormat = ConstantString.STR_DATE } };
            GridViewColumn _Col_wBorrowerDate_CH = new GridViewColumn { Header = Lang.txtBorrowerDate_CH, DisplayMemberBinding = new Binding("wBorrowerDate") { StringFormat = ConstantString.STR_DATE } };
            GridViewColumn _Col_wToCurrCode = new GridViewColumn { Header = Lang.global_txtExchangeCurrCode, DisplayMemberBinding = new Binding("wToCurrCode") };
            GridViewColumn _Col_wBFRemain_RatedTo = new GridViewColumn { Header = Lang.txtOutstandAmt10K_RatedTo, DisplayMemberBinding = new Binding("wBFRemain_RatedTo") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wInAmt_RatedTo = new GridViewColumn { Header = Lang.global_txtPenaltyAmt10K_RatedTo, DisplayMemberBinding = new Binding("wInAmt_RatedTo") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };


            //PopupAgentExpCredit
            GridViewColumn _Col_wExpAgentCode = new GridViewColumn { Header = Lang.mAgentCode, CellTemplate = Application.Current.FindResource("Template_AgentCode_wAgentCode") as DataTemplate };
            GridViewColumn _Col_wExpCreditAmt = new GridViewColumn { Header = Lang.txtExpCreditAmt, DisplayMemberBinding = new Binding("wExpCreditAmtString") };
            GridViewColumn _Col_wExpUnlimtedCredit = new GridViewColumn { Header = Lang.txtExpUnlimitedCredit, DisplayMemberBinding = new Binding("wUnlimitedCredit") };

            //SCM客人概況
           // GridViewColumn _Col_wTelbCustomerID = new GridViewColumn { Header = Lang.wTelbLoginID, DisplayMemberBinding = new Binding("wTelbCustomerID") }; //SCMReview
            //GridViewColumn _Col_wTelBChip = new GridViewColumn { Header = Lang.txtTotCustCashChip, DisplayMemberBinding = new Binding("wTelBChip") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            //GridViewColumn _Col_wCustWallet = new GridViewColumn { Header = Lang.txtTotCustWallet, DisplayMemberBinding = new Binding("wAmount") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };


            GridViewColumn _Col_wAmount_Exp = new GridViewColumn { Header = Lang.wAmount, DisplayMemberBinding = new Binding("wAmount") { Converter = __decConverter, ConverterParameter = "N2" } };
            GridViewColumn _Col_wAmountHKD = new GridViewColumn { Header = Lang.txtAmountToHKD, DisplayMemberBinding = new Binding("wAmountHKD") { Converter = __decConverter, ConverterParameter = "N2" } };
            #endregion Define GridViewColumn

            #region Define Dev GridColumn

            ObservableCollection<GridColumn> _DevGridCol = new ObservableCollection<GridColumn>();

            // Template
            //裏面綁定的是wAgentCode_Display
            GridColumn _Dev_Col_wAgentCode = new GridColumn { Header = Lang.global_txtAgent, CellTemplate = Application.Current.FindResource("Dev_Template_AgentCode") as DataTemplate, Width = 200, Binding = new Binding("wAgentCode_Display") };
            //裏面綁定的是wAgentCode_Display,  但wAgentCodeIn參數為 wAgentCodeIn_Display
            GridColumn _Dev_Col_wAgentCodeIn_Display = new GridColumn { Header = Lang.global_txtAgent, CellTemplate = Application.Current.FindResource("Template_AgentCodeIn_Display") as DataTemplate };
            //裏面綁定的是wAgentCode
            GridColumn _Dev_Col_wAgentCode_wAgentCode = new GridColumn { Header = Lang.global_txtAgent, CellTemplate = Application.Current.FindResource("Template_AgentCode_wAgentCode") as DataTemplate };
            GridColumn _Dev_Col_wDnAgentCode_wAgentCode = new GridColumn { Header = Lang.txtUnderAgent + Lang.global_txtAgent, CellTemplate = Application.Current.FindResource("Template_DnAgentCode") as DataTemplate };
            GridColumn _Dev_Col_wRefNo = new GridColumn { Header = Lang.wRefNo, CellTemplate = Application.Current.FindResource("Dev_Template_IOURefNo") as DataTemplate };
            GridColumn _Dev_Col_wRemark = new GridColumn { Header = Lang.wRemark, CellTemplate = Application.Current.FindResource("Template_Remark") as DataTemplate };
            GridColumn _Dev_Col_wResponse = new GridColumn { Header = Lang.wResponse, CellTemplate = Application.Current.FindResource("Template_Remark") as DataTemplate };

            // Text
            GridColumn _Dev_Col_wCompName = new GridColumn { Header = Lang.wComp, Binding = new Binding("wCompName") };
            GridColumn _Dev_Col_wCompCName = new GridColumn { Header = Lang.wComp, Binding = new Binding("wCompCName") };
            GridColumn _Dev_Col_wCageCName = new GridColumn { Header = Lang.wComp, Binding = new Binding("wCageCName") };
            GridColumn _Dev_Col_wAgentCName = new GridColumn { Header = Lang.global_txtCName, Binding = new Binding("wAgentCName") };
            GridColumn _Dev_Col_wDnAgentCName = new GridColumn { Header = Lang.global_txtCName, Binding = new Binding("wDnAgentCName") };
            GridColumn _Dev_Col_wBorrower = new GridColumn { Header = Lang.global_txtBorrower, Binding = new Binding("wBorrower") };
            GridColumn _Dev_Col_wCreditDay = new GridColumn { Header = Lang.txtNumOfDay, Binding = new Binding("wCreditDay") };
            GridColumn _Dev_Col_wDaysPassed = new GridColumn { Header = Lang.wDaysPassed, Binding = new Binding("wDaysPassed") };
            GridColumn _Dev_Col_wRealCustName = new GridColumn { Header = Lang.txtHasRealCustName, Binding = new Binding("wRealCustName") };


            DataTemplate _Dev_Col_dt = new DataTemplate();
            FrameworkElementFactory _Dev_Col_factory = new FrameworkElementFactory(typeof(TextBlock));
            _Dev_Col_factory.SetBinding(TextBlock.TextProperty, new Binding("wDaysLeft"));//the second parameter should be bind
            _Dev_Col_factory.SetValue(TextBlock.ForegroundProperty, new Binding("wDaysLeft") { Converter = new SmallerRedElseGreenConverter(), ConverterParameter = 0 });
            _Dev_Col_dt.VisualTree = _Dev_Col_factory;
            GridColumn _Dev_Col_wDaysLeft = new GridColumn { Header = Lang.wDaysLeft, CellTemplate = _dt };

            GridColumn _Dev_Col_wUpdBy = new GridColumn { Header = Lang.wUpdBy, Binding = new Binding("wUpdBy") };
            GridColumn _Dev_Col_wUpdByCName = new GridColumn { Header = Lang.wUpdBy, Binding = new Binding("wUpdByCName") };
            GridColumn _Dev_Col_wRefNo_Text = new GridColumn { Header = Lang.wRefNo, Binding = new Binding("wRefNo") };
            GridColumn _Dev_Col_wDayIssueInterest = new GridColumn { Header = Lang.txtIssueInterestDate, Binding = new Binding("wDayIssueInterest") };
            GridColumn _Dev_Col_iouAgentCode = new GridColumn { Header = Lang.txtiouAgentCode, Binding = new Binding("wAgentCode_Display") };
            GridColumn _Dev_Col_iouAgentName = new GridColumn { Header = Lang.txtiouAgentName, Binding = new Binding("wAgentCName") };
            GridColumn _Dev_Col_wSite = new GridColumn { Header = Lang.txtArea, Binding = new Binding("wSite") };
            GridColumn _Dev_Col_wFreezeAgentCode = new GridColumn { Header = Lang.global_txtAgent, Binding = new Binding("wFreezeAgentCode") };
            GridColumn _Dev_Col_wFreezeAgentCName = new GridColumn { Header = Lang.global_txtCName, Binding = new Binding("wFreezeAgentCName") };
            GridColumn _Dev_Col_wDepositor = new GridColumn { Header = Lang.wDepositor, Binding = new Binding("wDepositor") };
            GridColumn _Dev_Col_wCustName = new GridColumn { Header = Lang.wCustName, Binding = new Binding("wCustName") };
            GridColumn _Dev_Col_wVoucherNo = new GridColumn { Header = Lang.wVoucherNo, Binding = new Binding("wVoucherNo") };
            GridColumn _Dev_Col_wRoomNo = new GridColumn { Header = Lang.wRoomNo, Binding = new Binding("wRoomNo") };
            GridColumn _Dev_Col_wExpTypeCode = new GridColumn { Header = Lang.wExpTypeCode, Binding = new Binding("wExpTypeCode") };
            GridColumn _Dev_Col_wExpDesc = new GridColumn { Header = Lang.wExpDesc, Binding = new Binding("wExpDesc") };
            GridColumn _Dev_Col_wUnit = new GridColumn { Header = Lang.wUnit, Binding = new Binding("wUnit") };
            GridColumn _Dev_Col_wRoomCfmCode = new GridColumn { Header = Lang.wRoomCfmCode, Binding = new Binding("wRoomCfmCode") };
            GridColumn _Dev_Col_wChipCode = new GridColumn { Header = Lang.global_txtChip, Binding = new Binding("wChipCode") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.ChipCodeOptLst.Options } };
            GridColumn _Dev_Col_wYearMth = new GridColumn { Header = Lang.txtYearMth, Binding = new Binding("wYearMth") };
            GridColumn _Dev_Col_wSettleAmt_CurMthEnd_Inst = new GridColumn { Header = Lang.txtCurrentSettleAmt_MthEnd_Inst, Binding = new Binding("wSettleAmt_CurMthEnd_Inst") { Converter = new ProperDecimalConverter(), ConverterParameter = "N2" } };
            GridColumn _Dev_Col_wExpirePeriod = new GridColumn { Header = Lang.wExpirePeriod, Binding = new Binding("wExpirePeriod") };
            GridColumn _Dev_Col_wRemark_Instant = new GridColumn { Header = Lang.txtMthEndInstantDtl, Binding = new Binding("wRemark_Instant") };
            GridColumn _Dev_Col_txtAmount = new GridColumn { Header = Lang.wAmount, Binding = new Binding("wAmount") { Converter = new ProperDecimalConverter(), ConverterParameter = "N2" } };
            GridColumn _Dev_Col_txtOutstandAmt = new GridColumn { Header = Lang.txtOutstandAmt, Binding = new Binding("wOutstandAmt") { Converter = new ProperDecimalConverter(), ConverterParameter = "N2" } };
            GridColumn _Dev_Col_wRollTypeCodeCName = new GridColumn { Header = Lang.txtRollTypeCode, Binding = new Binding("wRollTypeCodeCName") };

            //DateTime
            GridColumn _Dev_Col_wCheckOutDateTime = new GridColumn { Header = Lang.txtIOUTime, Binding = new Binding("wCheckOutDateTime") { StringFormat = ConstantString.STR_DATETIME } };
            GridColumn _Dev_Col_wUpdDt = new GridColumn { Header = Lang.wUpdDt, Binding = new Binding("wUpdDt") { StringFormat = ConstantString.STR_DATETIME } };
            GridColumn _Dev_Col_wInterestDate = new GridColumn { Header = Lang.wInterestDateTime, Binding = new Binding("wInterestDate") { StringFormat = ConstantString.STR_DATE } };
            GridColumn _Dev_Col_SettlementDate = new GridColumn { Header = Lang.txtSettlementDate, Binding = new Binding("wCheckOutDateTime") { StringFormat = ConstantString.STR_DATETIME } };
            GridColumn _Dev_Col_wDate = new GridColumn { Header = Lang.global_txtInputDate, Binding = new Binding("wDate") { StringFormat = ConstantString.STR_DATE } };
            GridColumn _Dev_Col_wCurDateTime = new GridColumn { Header = Lang.wCurDateTime, Binding = new Binding("wCurDateTime") { StringFormat = ConstantString.STR_DATETIME } };
            GridColumn _Dev_Col_wRoomBookDt = new GridColumn { Header = Lang.wRoomBookDt, Binding = new Binding("wRoomBookDt") { StringFormat = ConstantString.STR_DATE } };
            GridColumn _Dev_Col_wRoomCheckInDt = new GridColumn { Header = Lang.wRoomCheckInDt, Binding = new Binding("wRoomCheckInDt") { StringFormat = ConstantString.STR_DATE } };
            GridColumn _Dev_Col_wRoomDeptDt = new GridColumn { Header = Lang.wRoomDeptDt, Binding = new Binding("wRoomDeptDt ") { StringFormat = ConstantString.STR_DATETIME } };
            GridColumn _Dev_Col_wVoucherDt = new GridColumn { Header = Lang.wVoucherDt, Binding = new Binding("wVoucherDt ") { StringFormat = ConstantString.STR_DATE } };

            // Amount
            GridColumn _Dev_Col_wCapitalAmt = new GridColumn { Header = Lang.wCapitalAmt, Binding = new Binding("wCapitalAmt") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wCapitalAmtHKD = new GridColumn { Header = Lang.wCapitalAmtHKD, Binding = new Binding("wCapitalAmtHKD") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wForeignCapitalAmt = new GridColumn { Header = Lang.wForeignCapitalAmt, Binding = new Binding("wForeignCapitalAmt") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wCreditAmt = new GridColumn { Header = Lang.wCreditAmt, Binding = new Binding("wCreditAmt") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wCreditAmtHKD = new GridColumn { Header = Lang.wCreditAmtHKD, Binding = new Binding("wCreditAmtHKD") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wAmount = new GridColumn { Header = Lang.txtIOU10k, Binding = new Binding("wAmount") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wPendingAmount = new GridColumn { Header = Lang.wPendingAmount, Binding = new Binding("wOutstanding") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wOutstanding = new GridColumn { Header = Lang.wPendingAmount, Binding = new Binding("wOutstanding") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wOutstanding_TextAmt = new GridColumn { Header = Lang.global_txtAmount10k, Binding = new Binding("wOutstanding") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wRealDeduction = new GridColumn { Header = Lang.wDeduct_10K, Binding = new Binding("wRealDeduction") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wRealOutStanding = new GridColumn { Header = Lang.wRealOutStanding_10K, Binding = new Binding("wRealOutStanding") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wMthInterestAmt = new GridColumn { Header = Lang.wMthInterestAmt, Binding = new Binding("wAmount") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wFreezeAmt = new GridColumn { Header = Lang.wFreezeAmt, Binding = new Binding("wOutstanding") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wConfrimInterestAmount = new GridColumn { Header = Lang.txtInterest, Binding = new Binding("wConfrimInterestAmount") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wConfrimPoint = new GridColumn { Header = Lang.wConfirmPoint, Binding = new Binding("wConfrimPoint") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wRollingAmt = new GridColumn { Header = Lang.wRollingAmt, Binding = new Binding("wRollingAmt") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wCashChip = new GridColumn { Header = Lang.wCashChip_Tenk, Binding = new Binding("wCashChip") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wGrpTotAmt_Cash = new GridColumn { Header = Lang.wCashChip_ToNew_Tenk, Binding = new Binding("wGrpTotAmt_Cash") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wNNChip = new GridColumn { Header = Lang.wNNChip10k, Binding = new Binding("wNNChip") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wTotalAmount = new GridColumn { Header = Lang.wTotalAmount10k, Binding = new Binding("wTotalAmount") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wAmount_CashChip = new GridColumn { Header = Lang.wCashChip_Tenk, Binding = new Binding("wAmount") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wGrpTotAmt = new GridColumn { Header = Lang.wTotalAmount10k, Binding = new Binding("wGrpTotAmt") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wAmount_Total = new GridColumn { Header = Lang.wSumAmount, Binding = new Binding("wAmount") { StringFormat = ConstantString.STR_AMT_FORMAT } };
            GridColumn _Dev_Col_wRoomExpAmt = new GridColumn { Header = Lang.wRoomExpAmt, Binding = new Binding("wRoomExpAmt") { StringFormat = ConstantString.STR_AMT_FORMAT } };
            GridColumn _Dev_Col_wPrice = new GridColumn { Header = Lang.wPrice, Binding = new Binding("wPrice") { StringFormat = ConstantString.STR_AMT_FORMAT } };
            GridColumn _Dev_Col_wCashRollS = new GridColumn { Header = Lang.wCashRollS_10k, Binding = new Binding("wCashRollS") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wCashRollC = new GridColumn { Header = Lang.wCashRollC_10k, Binding = new Binding("wCashRollC") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wIOURoll = new GridColumn { Header = Lang.wIOURoll_10k, Binding = new Binding("wIOURoll") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wCIOURoll = new GridColumn { Header = Lang.wCIOURoll_10k, Binding = new Binding("wCIOURoll") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wTotRollAmt = new GridColumn { Header = Lang.wTotRollAmt_10k, Binding = new Binding("wTotRollAmt") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wDailyBal = new GridColumn { Header = Lang.wDailyBal, Binding = new Binding("wDailyBal") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wMthBal = new GridColumn { Header = Lang.wMthBal, Binding = new Binding("wMthBal") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wCageDailyBal = new GridColumn { Header = Lang.wCageDailyBal, Binding = new Binding("wCageDailyBal") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wCageMthBal = new GridColumn { Header = Lang.wCageMthBal, Binding = new Binding("wCageMthBal") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wPendingAmount_wPendingAmount = new GridColumn { Header = Lang.wPendingAmount, Binding = new Binding("wPendingAmount") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wOutstandAmt = new GridColumn { Header = Lang.wPendingAmount, Binding = new Binding("wOutstandAmt") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wOutstandAmtHKD = new GridColumn { Header = Lang.wOutstandAmountHKD, Binding = new Binding("wOutstandAmtHKD") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };

            GridColumn _Dev_Col_wIOUFreezeAmt = new GridColumn { Header = Lang.wFreezeAmt, Binding = new Binding("wIOUFreezeAmt") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wMthInterestAmt_V2 = new GridColumn { Header = Lang.wMthInterestAmt, Binding = new Binding("wMthInterestAmt") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wOutstanding_V2 = new GridColumn { Header = Lang.wPendingAmount, Binding = new Binding("wOutstanding_Sum") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wRealOutStanding_V2 = new GridColumn { Header = Lang.wRealOutStanding_10K, Binding = new Binding("wRealOutstanding_Sum") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };

            GridColumn _Dev_Col_wOutstanding_V2_OD = new GridColumn { Header = Lang.wPendingAmount, Binding = new Binding("wOutstanding_OD_Sum") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wRealOutStanding_V2_OD = new GridColumn { Header = Lang.wRealOutStanding_10K, Binding = new Binding("wRealOutstanding_OD_Sum") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };

            GridColumn _Dev_Col_wOutstanding_V2_NS = new GridColumn { Header = Lang.wPendingAmount, Binding = new Binding("wOutstanding_NSettle") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wOutstanding_V2_Store = new GridColumn { Header = Lang.wPendingAmount, Binding = new Binding("wOutstanding_Store") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };

            //Type
            GridColumn _Dev_Col_wIOUType = new GridColumn { Header = Lang.global_txtTypeCode, Binding = new Binding("wIOUType") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.IOUTypeLst.Options } };
            GridColumn _Dev_Col_wCurrCode = new GridColumn { Header = Lang.global_txtCurrCode, Binding = new Binding("wCurrCode") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.CurrCodeLst.Options } };
            GridColumn _Dev_Col_wCurCode = new GridColumn { Header = Lang.global_txtCurrCode, Binding = new Binding("wCurCode") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.CurrCodeLst.Options } };
            GridColumn _Dev_Col_wTranType_Chip = new GridColumn { Header = Lang.wType, Binding = new Binding("wTranType") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.ChipTranTypeLst.Options } };
            GridColumn _Dev_Col_wTranType_IOU = new GridColumn { Header = Lang.global_txtTypeCode, Binding = new Binding("wTranType") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.IOUTranTypeLst.Options_IOU } };
            GridColumn _Dev_Col_wMType = new GridColumn { Header = Lang.global_txtTypeCode, Binding = new Binding("wMType") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.AgentSummaryMTypeLst.Options } };

            //集團
            GridColumn _Dev_Col_wBAmount = new GridColumn { Header = Lang.wBAmount_10k, Binding = new Binding("wBAmount") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wBChip_Win = new GridColumn { Header = Lang.global_txtChipWin, Binding = new Binding("wBChip_Win") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wBChip_Store = new GridColumn { Header = Lang.typeChip_StoreC, Binding = new Binding("wBChip_Store") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wBAmountHKD = new GridColumn { Header = Lang.txtToHKD, Binding = new Binding("wBAmountHKD") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wHoldChipAmt = new GridColumn { Header = Lang.global_txtHoldChipAmt10K, Binding = new Binding("wHoldChipAmt") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wHoldChipAmtHKD = new GridColumn { Header = Lang.txtToHKD, Binding = new Binding("wHoldChipAmtHKD") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };

            //還款方案
            GridColumn _Dev_Col_wIOUNonOutstandingExpire = new GridColumn { Header = Lang.wIOUNonOutstandingExpire, Binding = new Binding("wIOUNonOutstandingExpire") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wIOUOutstandingExpire = new GridColumn { Header = Lang.wIOUOutstandingExpire, Binding = new Binding("wIOUOutstandingExpire") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wOperationNonOutstandingExpire = new GridColumn { Header = Lang.wOperationNonOutstandingExpire, Binding = new Binding("wOperationNonOutstandingExpire") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wOperationOutstandingExpire = new GridColumn { Header = Lang.wOperationOutstandingExpire, Binding = new Binding("wOperationOutstandingExpire") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wForeignNonOutstandingExpire = new GridColumn { Header = Lang.wForeignNonOutstandingExpire, Binding = new Binding("wForeignNonOutstandingExpire") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wForeignOutstandingExpire = new GridColumn { Header = Lang.wForeignOutstandingExpire, Binding = new Binding("wForeignOutstandingExpire") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wLastContactDate = new GridColumn { Header = "", CellTemplate = Application.Current.FindResource("Template_PaymentSolution_Date") as DataTemplate };

            //還款方案Dtl
            GridViewColumn _Col_wIOUOverdue = new GridViewColumn { Header = Lang.wIOUOutstandingExpire, DisplayMemberBinding = new Binding("wIOUOverdue") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wPenalty = new GridViewColumn { Header = Lang.wPenalty, DisplayMemberBinding = new Binding("wPenalty") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wIOUOutstanding = new GridViewColumn { Header = Lang.wIOUOutstanding, DisplayMemberBinding = new Binding("wIOUOutstanding") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wIOUOutstandingF = new GridViewColumn { Header = Lang.wIOUOutstandingF, DisplayMemberBinding = new Binding("wIOUOutstandingF") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wIOUOutstandingY = new GridViewColumn { Header = Lang.wIOUOutstandingY, DisplayMemberBinding = new Binding("wIOUOutstandingY") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wIOUOutstadningTTL = new GridViewColumn { Header = Lang.wTotMarkerOutstandingAmt, DisplayMemberBinding = new Binding("wIOUOutstadningTTL") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wSolution = new GridViewColumn { Header = Lang.wSolution, CellTemplate = Application.Current.FindResource("Template_PaymentSolution_wSolution") as DataTemplate };
            GridViewColumn _Col_wLabel = new GridViewColumn { Header = Lang.wLabel, CellTemplate = Application.Current.FindResource("Template_PaymentSolution_wLabel") as DataTemplate };

            //PopCS_CA_Rolling
            GridColumn _Dev_Col_wRollAmt = new GridColumn { Header = Lang.wRollingAmt, Binding = new Binding("wRolling") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wRollAmtHKD = new GridColumn { Header = Lang.txtToHKD, Binding = new Binding("wRollingHKD") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };

            //PopCS_CA_ChipTranI
            GridColumn _Dev_Col_wIAmount = new GridColumn { Header = Lang.wCashChip_Tenk, Binding = new Binding("wIAmount") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wIAmountHKD = new GridColumn { Header = Lang.txtToHKD, Binding = new Binding("wIAmountHKD") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };

            //PopCS_CI_M_Amount
            GridColumn _Dev_Col_wMthInterest = new GridColumn { Header = Lang.wMthInterestAmt, Binding = new Binding("wMthInterestAmt") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wMthInterestAmtHKD = new GridColumn { Header = Lang.txtToHKD, Binding = new Binding("wMthInterestAmtHKD") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };

            //PopupGetAgentComm, PopupGetAgentSharePoint, PopupGetAgentNonSharePoint
            GridColumn _Dev_Col_wCommRate = new GridColumn { Header = Lang.wCommRate, Binding = new Binding("wCommRate") };
            GridColumn _Dev_Col_wDrinkRate = new GridColumn { Header = Lang.wDrinkRate, Binding = new Binding("wDrinkRate") };
            GridColumn _Dev_Col_wRollingOrg = new GridColumn { Header = Lang.wRolling, Binding = new Binding("wRollingOrg") { StringFormat = ConstantString.STR_AMT_FORMAT } };
            GridColumn _Dev_Col_wCommOrg = new GridColumn { Header = Lang.wComm, Binding = new Binding("wCommOrg") { StringFormat = ConstantString.STR_AMT_FORMAT } };
            GridColumn _Dev_Col_wDrinkShareOrg = new GridColumn { Header = Lang.wDrinkShare, Binding = new Binding("wDrinkShareOrg") { StringFormat = ConstantString.STR_AMT_FORMAT } };
            GridColumn _Dev_Col_wDrinkNonShareOrg = new GridColumn { Header = Lang.wDrinkNonShare, Binding = new Binding("wDrinkNonShareOrg") { StringFormat = ConstantString.STR_AMT_FORMAT } };
            GridColumn _Dev_Col_wDrinkGrpStr = new GridColumn { Header = Lang.wDrinkGrp, Binding = new Binding("wDrinkGrpStr") };
            GridColumn _Dev_Col_wIsLocalCapitalStr = new GridColumn { Header = Lang.wIsLocalCapital, Binding = new Binding("wIsLocalCapitalStr") };

            #endregion Define Dev GridColumn


            #region Grid Template

            switch (pValueObj.pPage) {
                case "PopGetExpTranByAgentCage_Int":
                case "PopGetExpTranByAgentCage_Ext":
                    _GridView.Columns.Add(_Col_wCompCName);
                    _GridView.Columns.Add(_Col_wCurCode);
                    _GridView.Columns.Add(_Col_wAmount_Exp);
                    _GridView.Columns.Add(_Col_wAmountHKD);
                    break;

                // CompAllStatus 集團概況
                case "PopCS_CA_ChipTranB":
                    _GridView.Columns.Add(_Col_wCageCName);
                    _GridView.Columns.Add(_Col_wCurrCode);
                    _GridView.Columns.Add(_Col_wBChip_Win);
                    _GridView.Columns.Add(_Col_wBChip_Store);
                    _GridView.Columns.Add(_Col_wBAmount);
                    break;
                case "PopCS_CA_HoldChipAmt":
                    _GridView.Columns.Add(_Col_wCageCName);
                    _GridView.Columns.Add(_Col_wCurrCode);
                    _GridView.Columns.Add(_Col_wHoldChipAmt);
                    break;
                case "PopCS_CA_ChipTranI":
                    _GridView.Columns.Add(_Col_wCageCName);
                    _GridView.Columns.Add(_Col_wCurrCode);
                    _GridView.Columns.Add(_Col_wIAmount);
                    break;
                case "PopCS_CA_IOU":
                case "PopCS_CA_IOU_P":
                    _GridView.Columns.Add(_Col_wCageCName);
                    _GridView.Columns.Add(_Col_wRefNo);
                    _GridView.Columns.Add(_Col_wAgentCode_wAgentCode);
                    _GridView.Columns.Add(_Col_wAgentCName);
                    _GridView.Columns.Add(_Col_wCurDateTime);
                    _GridView.Columns.Add(_Col_wBorrower);
                    _GridView.Columns.Add(_Col_wCurrCode);
                    _GridView.Columns.Add(_Col_wAmount);
                    _GridView.Columns.Add(_Col_wOutstanding);
                    _GridView.Columns.Add(_Col_wIOUType);
                    _GridView.Columns.Add(_Col_wCreditDay);
                    _GridView.Columns.Add(_Col_wDaysPassed);
                    _GridView.Columns.Add(_Col_wDaysLeft);
                    _GridView.Columns.Add(_Col_wRemark);
                    _GridView.Columns.Add(_Col_wUpdBy);
                    break;
                case "PopCS_CA_IOUPenalty":
                    _GridView.Columns.Add(_Col_wMType);
                    _GridView.Columns.Add(_Col_wOutstandAmtHKD);
                    break;
                case "PopCS_CA_Exp":
                    _GridView.Columns.Add(_Col_wCageCName);
                    _GridView.Columns.Add(_Col_wDate);
                    _GridView.Columns.Add(_Col_wCurDateTime);
                    _GridView.Columns.Add(_Col_wCustName);
                    _GridView.Columns.Add(_Col_wVoucherNo);
                    _GridView.Columns.Add(_Col_wRoomNo);
                    _GridView.Columns.Add(_Col_wExpTypeCode);
                    _GridView.Columns.Add(_Col_wExpDesc);
                    _GridView.Columns.Add(_Col_wUnit);
                    _GridView.Columns.Add(_Col_wCurCode);
                    _GridView.Columns.Add(_Col_wPrice);
                    _GridView.Columns.Add(_Col_wAmount_Total);
                    _GridView.Columns.Add(_Col_wAmountHKD_Total);//2018-02-24 R#44410,OP#14782 [BTM API]AgentCard加消費貨幣和金額參數 (Branch:TeamB-MemberShip)
                    _GridView.Columns.Add(_Col_wRoomExpAmt);
                    _GridView.Columns.Add(_Col_wRoomBookDt);
                    _GridView.Columns.Add(_Col_wRoomCheckInDt);
                    _GridView.Columns.Add(_Col_wRoomDeptDt);
                    _GridView.Columns.Add(_Col_wRemark);
                    _GridView.Columns.Add(_Col_wRoomCfmCode);
                    _GridView.Columns.Add(_Col_wVoucherDt);
                    break;
                //轉碼概況
                case "PopCS_CA_Rolling":
                case "PopCS_CA_Rolling_Instant":
                    _GridView.Columns.Add(_Col_wCageCName);
                    _GridView.Columns.Add(_Col_wCurrCode);
                    _GridView.Columns.Add(_Col_wRollAmt);
                    break;
                case "PopGetAgentSummary_RollingAmtDtl":
                    _GridView.Columns.Add(_Col_wCompCName);
                    _GridView.Columns.Add(_Col_wRollingAmt);
                    break;
                case "PopupDLAgentExpCredit":
                    _GridView.Columns.Add(_Col_wAgentCode);
                    _GridView.Columns.Add(_Col_wExpCreditAmt);
                    _GridView.Columns.Add(_Col_wExpUnlimtedCredit);
                    break;
                case "PopBFDrink":
                    _GridView.Columns.Add(_Col_wYearMth);
                    //_GridView.Columns.Add(_Col_wCompCName);
                    _GridView.Columns.Add(_Col_wCageCName);
                    _GridView.Columns.Add(_Col_txtAmount);
                    _GridView.Columns.Add(_Col_wSettleAmt_CurMthEnd_Inst);
                    _GridView.Columns.Add(_Col_txtOutstandAmt);
                    _GridView.Columns.Add(_Col_wRemark);
                    _GridView.Columns.Add(_Col_wExpirePeriod);
                    _GridView.Columns.Add(_Col_wRemark_Instant);

                    break;
                case "PopEXPDrink":

                    //_GridView.Columns.Add(_Col_wCompCName);
                    _GridView.Columns.Add(_Col_wCageCName);
                    _GridView.Columns.Add(_Col_wDate);
                    _GridView.Columns.Add(_Col_wCurDateTime);
                    _GridView.Columns.Add(_Col_wCustName);
                    _GridView.Columns.Add(_Col_wVoucherNo);
                    _GridView.Columns.Add(_Col_wRoomNo);
                    _GridView.Columns.Add(_Col_wExpTypeCode);
                    _GridView.Columns.Add(_Col_wExpDesc);
                    _GridView.Columns.Add(_Col_wUnit);
                    _GridView.Columns.Add(_Col_wCurCode);
                    _GridView.Columns.Add(_Col_wPrice);
                    _GridView.Columns.Add(_Col_wAmount_Total);
                    _GridView.Columns.Add(_Col_wAmountHKD_Total);//2018-02-24 R#44410,OP#14782 [BTM API]AgentCard加消費貨幣和金額參數 (Branch:TeamB-MemberShip)
                    _GridView.Columns.Add(_Col_wRoomExpAmt);
                    _GridView.Columns.Add(_Col_wRoomBookDt);
                    _GridView.Columns.Add(_Col_wRoomCheckInDt);
                    _GridView.Columns.Add(_Col_wRoomDeptDt);
                    _GridView.Columns.Add(_Col_wRemark);
                    _GridView.Columns.Add(_Col_wRoomCfmCode);
                    _GridView.Columns.Add(_Col_wVoucherDt);

                    break;

                case "PopCurrMTHDrink":
                    _GridView.Columns.Add(_Col_wCompCName);
                    _GridView.Columns.Add(_Col_wAgentCode_wAgentCode);
                    _GridView.Columns.Add(_Col_wAgentCName);
                    _GridView.Columns.Add(_Col_wDnAgentCode_wAgentCode);
                    _GridView.Columns.Add(_Col_wDnAgentCName);
                    _GridView.Columns.Add(_Col_wRollTypeCodeCName);
                    _GridView.Columns.Add(_Col_wCurrCode);
                    _GridView.Columns.Add(_Col_wRollingOrg);
                    _GridView.Columns.Add(_Col_wDrinkRate);
                    _GridView.Columns.Add(_Col_wDrinkShareOrg);
                    _GridView.Columns.Add(_Col_wDrinkNonShareOrg);
                    _GridView.Columns.Add(_Col_wDrinkGrpStr);
                    break;

                case "PopPaymentMethod":
                    _GridView.Columns.Add(_Col_wAgentCode);
                    _GridView.Columns.Add(_Col_wAgentCName);
                    _GridView.Columns.Add(_Col_wIOUNonOutstandingExpire);
                    _GridView.Columns.Add(_Col_wIOUOutstandingExpire);
                    _GridView.Columns.Add(_Col_wOperationNonOutstandingExpire);
                    _GridView.Columns.Add(_Col_wOperationOutstandingExpire);
                    _GridView.Columns.Add(_Col_wForeignNonOutstandingExpire);
                    _GridView.Columns.Add(_Col_wForeignOutstandingExpire);
                    _GridView.Columns.Add(_Col_wDayPassed);
                    _GridView.Columns.Add(_Col_wResponse);
                    _GridView.Columns.Add(_Col_wLastContactDate);

                    break;

                case "PopPaymentMethodDtl":
                    _GridView.Columns.Add(_Col_wDate);
                    _GridView.Columns.Add(_Col_wIOUOverdue);
                    _GridView.Columns.Add(_Col_wPenalty);
                    _GridView.Columns.Add(_Col_wIOUOutstanding);
                    _GridView.Columns.Add(_Col_wIOUOutstandingF);
                    _GridView.Columns.Add(_Col_wIOUOutstandingY);
                    _GridView.Columns.Add(_Col_wIOUOutstadningTTL);
                    _GridView.Columns.Add(_Col_wSolution);
                    _GridView.Columns.Add(_Col_wLabel);
                    _GridView.Columns.Add(_Col_wUpdByCName);

                    break;

                case "PopCS_CI_SO_Amount":
                    _GridView.Columns.Add(_Col_wCurrCode);
                    _GridView.Columns.Add(_Col_wCapitalAmt);
                    _GridView.Columns.Add(_Col_wForeignCapitalAmt);
                    _GridView.Columns.Add(_Col_wCapitalAmtHKD);
                    break;

                case "PopCS_CI_M_Amount":
                    _GridView.Columns.Add(_Col_wCageCName);
                    _GridView.Columns.Add(_Col_wCurrCode);
                    _GridView.Columns.Add(_Col_wMthInterest);
                    _GridView.Columns.Add(_Col_wMthInterestAmtHKD);
                    break;

                case "PopCS_CI_CREDITAMT_Amount":
                    _GridView.Columns.Add(_Col_wCurrCode);
                    _GridView.Columns.Add(_Col_wCreditAmt);
                    _GridView.Columns.Add(_Col_wCreditAmtHKD);
                    break;
            }
            #endregion

            #region Dev Grid Template

            switch (pValueObj.pPage) {
                //已簽額
                case "Dev_PopCS_wRealOutstanding_Sum":
                    _DevGridCol.Add(_Dev_Col_wAgentCode);
                    _DevGridCol.Add(_Dev_Col_wAgentCName);
                    _DevGridCol.Add(_Dev_Col_wCapitalAmt);
                    _DevGridCol.Add(_Dev_Col_wMthInterestAmt_V2);
                    _DevGridCol.Add(_Dev_Col_wIOUFreezeAmt);

                    _DevGridCol.Add(_Dev_Col_wOutstanding_V2);
                    _DevGridCol.Add(_Dev_Col_wRealOutStanding_V2);
                    break;

                //過期
                case "Dev_PopCS_wRealOutstanding_OD_Sum":
                    _DevGridCol.Add(_Dev_Col_wAgentCode);
                    _DevGridCol.Add(_Dev_Col_wAgentCName);
                    _DevGridCol.Add(_Dev_Col_wCapitalAmt);
                    _DevGridCol.Add(_Dev_Col_wMthInterestAmt_V2);
                    _DevGridCol.Add(_Dev_Col_wIOUFreezeAmt);

                    _DevGridCol.Add(_Dev_Col_wOutstanding_V2_OD);
                    _DevGridCol.Add(_Dev_Col_wRealOutStanding_V2_OD);
                    break;

                //未結算
                case "Dev_PopCS_wOutstanding_NSettle":
                    _DevGridCol.Add(_Dev_Col_wAgentCode);
                    _DevGridCol.Add(_Dev_Col_wAgentCName);
                    _DevGridCol.Add(_Dev_Col_wCapitalAmt);
                    _DevGridCol.Add(_Dev_Col_wMthInterestAmt_V2);
                    _DevGridCol.Add(_Dev_Col_wIOUFreezeAmt);

                    _DevGridCol.Add(_Dev_Col_wOutstanding_V2_NS);
                    break;

                //暫存未取
                case "Dev_PopCS_wOutstanding_Store":
                    _DevGridCol.Add(_Dev_Col_wAgentCode);
                    _DevGridCol.Add(_Dev_Col_wAgentCName);
                    _DevGridCol.Add(_Dev_Col_wCapitalAmt);
                    _DevGridCol.Add(_Dev_Col_wMthInterestAmt_V2);
                    _DevGridCol.Add(_Dev_Col_wIOUFreezeAmt);

                    _DevGridCol.Add(_Dev_Col_wOutstanding_V2_Store);
                    break;
                case "Dev_PopCS_CI_FREEZE_Amount":
                case "Dev_PopCS_CI_FREEZE_Amount_p":
                    _GridView.Columns.Add(_Col_iouAgentCode);
                    _GridView.Columns.Add(_Col_iouAgentName);
                    _GridView.Columns.Add(_Col_wFreezeAgentCode);
                    _GridView.Columns.Add(_Col_wFreezeAgentCName);
                    _GridView.Columns.Add(_Col_wFreezeAmt);
                    _GridView.Columns.Add(_Col_wRefNo);
                    break;

                case "Dev_PopCS_CI_EXPCREDITAMT_Amount_p":
                    _GridView.Columns.Add(_Col_wInterestDate);
                    _GridView.Columns.Add(_Col_wConfrimInterestAmount);
                    _GridView.Columns.Add(_Col_wConfrimPoint);
                    break;

                case "Dev_PopCS_CI_SO_IOUNotExpired":
                case "Dev_PopCS_CI_SO_IOUNotExpired_p":
                case "Dev_PopCS_CI_CREDITAMTU_IOUNotExpired":
                case "Dev_PopCS_CI_CREDITAMTU_IOUNotExpired_p":
                case "Dev_PopCS_CI_CASHTYPECH_IOUNotExpired":
                case "Dev_PopCS_CI_SO_IOUExpired":
                case "Dev_PopCS_CI_SO_IOUExpired_p":
                case "Dev_PopCS_CI_CREDITAMTU_IOUExpired":
                case "Dev_PopCS_CI_CREDITAMTU_IOUExpired_p":
                case "Dev_PopCS_CI_CASHTYPECH_IOUExpired":
                case "Dev_PopCS_CI_SO_IOU":
                case "Dev_PopCS_CI_SO_IOU_p":
                case "Dev_PopCS_CI_CREDITAMTU_IOU":
                case "Dev_PopCS_CI_CREDITAMTU_IOU_p":
                case "Dev_PopCS_CI_CASHTYPECH_IOU":
                    _DevGridCol.Add(_Dev_Col_wCageCName);
                    _DevGridCol.Add(_Dev_Col_wAgentCode);
                    _DevGridCol.Add(_Dev_Col_wAgentCName);
                    _DevGridCol.Add(_Dev_Col_wCheckOutDateTime);
                    _DevGridCol.Add(_Dev_Col_wBorrower);
                    _DevGridCol.Add(_Dev_Col_wRealCustName);
                    _DevGridCol.Add(_Dev_Col_wRefNo);
                    _DevGridCol.Add(_Dev_Col_wAmount);
                    _DevGridCol.Add(_Dev_Col_wOutstanding);
                    //_DevGridCol.Add(_Dev_Col_wHoldIOUAmount);
                    //_DevGridCol.Add(_Dev_Col_wHoldIOUOutstanding);
                    _DevGridCol.Add(_Dev_Col_wRemark);
                    _DevGridCol.Add(_Dev_Col_wCreditDay);
                    _DevGridCol.Add(_Dev_Col_wDaysPassed);
                    _DevGridCol.Add(_Dev_Col_wDaysLeft);
                    _DevGridCol.Add(_Dev_Col_wUpdBy);

                    //--------------------------------------------

                    _GridView.Columns.Add(_Col_wCageCName);
                    _GridView.Columns.Add(_Col_wAgentCode);
                    _GridView.Columns.Add(_Col_wAgentCName);
                    _GridView.Columns.Add(_Col_wCheckOutDateTime);
                    _GridView.Columns.Add(_Col_wBorrower);
                    _GridView.Columns.Add(_Col_wRealCustName);
                    _GridView.Columns.Add(_Col_wRefNo);
                    _GridView.Columns.Add(_Col_wAmount);
                    _GridView.Columns.Add(_Col_wPendingAmount);
                    _GridView.Columns.Add(_Col_wHoldIOUAmount);
                    _GridView.Columns.Add(_Col_wHoldIOUOutstanding);
                    _GridView.Columns.Add(_Col_wHoldIOUAmountDiff);
                    _GridView.Columns.Add(_Col_wHoldIOUOutstandingDiff);
                    _GridView.Columns.Add(_Col_wRemark);
                    _GridView.Columns.Add(_Col_wCreditDay);
                    _GridView.Columns.Add(_Col_wDaysPassed);
                    _GridView.Columns.Add(_Col_wDaysLeft);
                    _GridView.Columns.Add(_Col_wUpdBy);
                    break;

                case "Dev_PopCS_CI_FOREIGN_IOUNotExpired":
                case "Dev_PopCS_CI_FOREIGN_IOUNotExpired_p":
                case "Dev_PopCS_CI_FOREIGN_IOUNotExpired_Loan":
                case "Dev_PopCS_CI_FOREIGN_IOUNotExpired_Loan_p":
                case "Dev_PopCS_CI_OPERATE_IOUNotExpired":
                case "Dev_PopCS_CI_OPERATE_IOUNotExpired_p":
                case "Dev_PopCS_CI_OPERATE_IOUNotExpired_Loan":
                case "Dev_PopCS_CI_OPERATE_IOUNotExpired_Loan_p":
                case "Dev_PopCS_CI_FOREIGN_IOUExpired":
                case "Dev_PopCS_CI_FOREIGN_IOUExpired_p":
                case "Dev_PopCS_CI_FOREIGN_IOUExpired_Loan":
                case "Dev_PopCS_CI_FOREIGN_IOUExpired_Loan_p":
                case "Dev_PopCS_CI_OPERATE_IOUExpired":
                case "Dev_PopCS_CI_OPERATE_IOUExpired_p":
                case "Dev_PopCS_CI_OPERATE_IOUExpired_Loan":
                case "Dev_PopCS_CI_OPERATE_IOUExpired_Loan_p":
                case "Dev_PopCS_CI_FOREIGN_IOU":
                case "Dev_PopCS_CI_FOREIGN_IOU_p":
                case "Dev_PopCS_CI_FOREIGN_IOU_Loan":
                case "Dev_PopCS_CI_FOREIGN_IOU_Loan_p":
                case "Dev_PopCS_CI_FOREIGN_IOU_Store":
                case "Dev_PopCS_CI_FOREIGN_IOU_Store_p":
                case "Dev_PopCS_CI_FOREIGN_IOU_NSettle":
                case "Dev_PopCS_CI_FOREIGN_IOU_NSettle_p":
                case "Dev_PopCS_CI_OPERATE_IOU":
                case "Dev_PopCS_CI_OPERATE_IOU_p":
                case "Dev_PopCS_CI_OPERATE_IOU_Loan":
                case "Dev_PopCS_CI_OPERATE_IOU_Loan_p":
                case "Dev_PopCS_CI_OPERATE_IOU_Store":
                case "Dev_PopCS_CI_OPERATE_IOU_Store_p":
                case "Dev_PopCS_CI_OPERATE_IOU_NSettle":
                case "Dev_PopCS_CI_OPERATE_IOU_NSettle_p":
                    _DevGridCol.Add(_Dev_Col_wCageCName);
                    _DevGridCol.Add(_Dev_Col_wSite);
                    _DevGridCol.Add(_Dev_Col_wAgentCode);
                    _DevGridCol.Add(_Dev_Col_wAgentCName);
                    _DevGridCol.Add(_Dev_Col_SettlementDate);
                    _DevGridCol.Add(_Dev_Col_wBorrower);
                    _DevGridCol.Add(_Dev_Col_wRefNo);
                    _DevGridCol.Add(_Dev_Col_wAmount);
                    _DevGridCol.Add(_Dev_Col_wOutstanding);
                    _DevGridCol.Add(_Dev_Col_wRemark);
                    _DevGridCol.Add(_Dev_Col_wCreditDay);
                    _DevGridCol.Add(_Dev_Col_wDaysPassed);
                    _DevGridCol.Add(_Dev_Col_wDaysLeft);
                    _DevGridCol.Add(_Dev_Col_wIOUType);
                    _DevGridCol.Add(_Dev_Col_wUpdBy);

                    //------------------------------------------------

                    _GridView.Columns.Add(_Col_wCageCName);
                    _GridView.Columns.Add(_Col_wSite);
                    _GridView.Columns.Add(_Col_wAgentCode);
                    _GridView.Columns.Add(_Col_wAgentCName);
                    _GridView.Columns.Add(_Col_SettlementDate);
                    _GridView.Columns.Add(_Col_wBorrower);
                    _GridView.Columns.Add(_Col_wRefNo);
                    _GridView.Columns.Add(_Col_wAmount);
                    _GridView.Columns.Add(_Col_wPendingAmount);
                    _GridView.Columns.Add(_Col_wRemark);
                    _GridView.Columns.Add(_Col_wCreditDay);
                    _GridView.Columns.Add(_Col_wDaysPassed);
                    _GridView.Columns.Add(_Col_wDaysLeft);
                    _GridView.Columns.Add(_Col_wIOUType);
                    _GridView.Columns.Add(_Col_wUpdBy);
                    break;

                case "Dev_PopCS_CI_wTTLIOUPenalty":
                case "Dev_PopCS_CI_wTTLIOUPenalty_F":
                case "Dev_PopCS_CI_wTTLIOUPenalty_Y":
                case "Dev_PopCS_CI_wIOUPenalty":

                case "Dev_PopCS_CI_wIOUPenalty_F":
                case "Dev_PopCS_CI_wIOUPenalty_Y":
                    _GridView.Columns.Add(_Col_wCompCName);
                    _GridView.Columns.Add(_Col_wYearMth);
                    _GridView.Columns.Add(_Col_wAgentCode);
                    _GridView.Columns.Add(_Col_wAgentCName);

                    _GridView.Columns.Add(_Col_wRefNo);
                    _GridView.Columns.Add(_Col_wPenaltyStartDate);
                    _GridView.Columns.Add(_Col_wCurrCode);
                    _GridView.Columns.Add(_Col_wBFRemain);

                    _GridView.Columns.Add(_Col_wRtnAmt);
                    _GridView.Columns.Add(_Col_wRtnDate);
                    _GridView.Columns.Add(_Col_wPenaltyDays);
                    _GridView.Columns.Add(_Col_wPenaltyRate);

                    _GridView.Columns.Add(_Col_wInAmt);
                    _GridView.Columns.Add(_Col_txtwRemainPenalty);
                    _GridView.Columns.Add(_Col_wIOUPenalty);
                    _GridView.Columns.Add(_Col_wRemark);
                    _GridView.Columns.Add(_Col_wUpdCName);
                    break;
                case "Dev_PopCS_CI_wIOUPenalty_CH"://OP#38950 新增現金M單利息到期日
                case "Dev_PopCS_CI_wTTLIOUPenalty_CH":
                    _GridView.Columns.Add(_Col_wCompCName);
                    _GridView.Columns.Add(_Col_wAgentCode);
                    _GridView.Columns.Add(_Col_wAgentCName);
                    _GridView.Columns.Add(_Col_wRefNo);
                    _GridView.Columns.Add(_Col_wBorrowerDate_CH);
                    _GridView.Columns.Add(_Col_wPenaltyStartDate);
                    _GridView.Columns.Add(_Col_wCurrCode);
                    //因爲罰息不Show， 所以跟原來的， _GridView.Columns.Add(_Col_wToCurrCode);
                    _GridView.Columns.Add(_Col_wBFRemain);
                    //因爲罰息不Show， 所以跟原來的，_GridView.Columns.Add(_Col_wBFRemain_RatedTo);
                    _GridView.Columns.Add(_Col_wPenaltyRate);
                    //UI上有重複個人借貸到期日
                    _GridView.Columns.Add(_Col_wPenaltyDays);
                    _GridView.Columns.Add(_Col_wInAmt);
                    //因爲罰息不Show， 所以跟原來的，_GridView.Columns.Add(_Col_wInAmt_RatedTo);
                    _GridView.Columns.Add(_Col_txtwRemainPenalty);
                    _GridView.Columns.Add(_Col_wIOUPenalty_CH_ExpiryDate);
                    _GridView.Columns.Add(_Col_wUpdCName);


                    break;
            }

            #endregion 


            #region Call Popup
            switch (pValueObj.pPage) {
                case "PopGetExpTranByAgentCage_Int":
                case "PopGetExpTranByAgentCage_Ext":
                    pValueObj.pRecord.ToString();
                    ((PopupAgentSummaryListModel)pValueObj.pObject).pView = _GridView;
                    CreatePopup(typeof(View.Popup.PopupAgentSummaryListView), "", (PopupAgentSummaryListModel)pValueObj.pObject, true, ActionType.INSERT);
                    break;
                //case "PopGetExpTranByAgentCage_Ext":
                //    pValueObj.pRecord.ToString();
                //CreatePopup(typeof(Agent.Popup.View.PopupByCageItemView),
                //                    "",
                //                    new ExpTranModel() { bMsg = "ExpBF", bAgentCodeIn = ((GetAgentCardInfo_MDDResult)pValueObj.pRecord).wAgentCodeIn, pCardCodeIn = ((GetAgentCardInfo_MDDResult)pValueObj.pRecord).wCardCodeIn, pYearMth = (string)pValueObj.pObject, pCardExpType = "I" },
                //                    true,
                //                    ActionType.NONE);
                //case "PopGetExpTranByAgentCage_Ext":
                //    CreatePopup(typeof(Agent.Popup.View.PopupByCageItemView),
                //                        "",
                //                        new ExpTranModel() { bMsg = "ExpBF", bAgentCodeIn = ((GetAgentCardInfo_MDDResult)pValueObj.pRecord).wAgentCodeIn, pCardCodeIn = ((GetAgentCardInfo_MDDResult)pValueObj.pRecord).wCardCodeIn, pYearMth = (string)pValueObj.pObject, pCardExpType = "E" },
                //                        true,
                //                        ActionType.NONE);
                //    break;
                case "PopGetAgentSummary_CustRatioDtl":

                    #region PopGetAgentSummary_CustRatioDtl


                    pValueObj.pRecord.ToString();
                    if (((GetAgentTypeRatioRp)pValueObj.pObject).wLst != null) {
                        CreatePopup(typeof(Agent.Popup.View.PopupByCageItemView),
                            "",
                            new ModelBase() { bData = (GetAgentTypeRatioRp)pValueObj.pObject, bMsg = "AgentTypeRatio" },
                            true,
                            ActionType.NONE);
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                    #endregion PopGetAgentSummary_CustRatioDtl
                    break;

                #region 業績Popup
                case "PopCS_CA_ChipTranB":
                    #region PopCS_CA_ChipTranB

                    pValueObj.pRecord.ToString();

                    //Add missed gridview value which cannot get from orginal viewmodel
                    if (((GetAgentSummary_AmountByCurrCodeResult)pValueObj.pRecord).wCurrCode != "HKD")
                        _GridView.Columns.Add(_Col_wBAmountHKD);
                    ((PopupAgentSummaryListModel)pValueObj.pObject).pView = _GridView;

                    CreatePopup(typeof(View.Popup.PopupAgentSummaryListView), "", (PopupAgentSummaryListModel)pValueObj.pObject, true, ActionType.INSERT);

                    break;

                #endregion
                case "PopCS_CA_HoldChipAmt":
                    #region PopCS_CA_HoldChipAmt

                    pValueObj.pRecord.ToString();

                    if (((GetAgentSummary_AmountByCurrCodeResult)pValueObj.pRecord).wCurrCode != "HKD")
                        _GridView.Columns.Add(_Col_wHoldChipAmtHKD);
                    ((PopupAgentSummaryListModel)pValueObj.pObject).pView = _GridView;
                    CreatePopup(typeof(View.Popup.PopupAgentSummaryListView), "", (PopupAgentSummaryListModel)pValueObj.pObject, true, ActionType.INSERT);

                    break;
                #endregion
                case "PopCS_CA_ChipTranI":
                    #region PopCS_CA_ChipTranI

                    pValueObj.pRecord.ToString();

                    if (((GetAgentSummary_AmountByCurrCodeResult)pValueObj.pRecord).wCurrCode != "HKD")
                        _GridView.Columns.Add(_Col_wIAmountHKD);
                    ((PopupAgentSummaryListModel)pValueObj.pObject).pView = _GridView;

                    CreatePopup(typeof(View.Popup.PopupAgentSummaryListView), "", (PopupAgentSummaryListModel)pValueObj.pObject, true, ActionType.INSERT);
                    break;
                #endregion
                case "PopCS_CA_IOU":
                    #region PopCS_CA_IOU

                    pValueObj.pRecord.ToString();

                    ((PopupListModel)pValueObj.pObject).pView = _GridView;
                    CreatePopup_List((PopupListModel)pValueObj.pObject);

                    break;
                #endregion
                case "PopCS_CA_IOU_P":
                    #region PopCS_CA_IOU_P

                    pValueObj.pRecord.ToString();

                    ((PopupListModel)pValueObj.pObject).pView = _GridView;
                    CreatePopup_List((PopupListModel)pValueObj.pObject);

                    break;
                #endregion
                case "PopCS_CA_IOUPenalty":
                    #region PopCS_CA_IOUPenalty

                    pValueObj.pRecord.ToString();

                    ((PopupAgentSummaryListModel)pValueObj.pObject).pView = _GridView;
                    CreatePopup(typeof(View.Popup.PopupAgentSummaryListView), "", (PopupAgentSummaryListModel)pValueObj.pObject, true, ActionType.INSERT);
                    break;
                #endregion
                case "PopCS_CA_Exp":
                    #region PopCS_CA_Exp

                    pValueObj.pRecord.ToString();

                    ((PopupListModel)pValueObj.pObject).pView = _GridView;
                    CreatePopup_List((PopupListModel)pValueObj.pObject);

                    break;
                #endregion
                case "PopCS_CA_Rolling":
                    #region PopCS_CA_Rolling

                    pValueObj.pRecord.ToString();

                    if (((GetAgentSummary_AmountByCurrCodeResult)pValueObj.pRecord).wCurrCode != "HKD")
                        _GridView.Columns.Add(_Col_wIAmountHKD);
                    ((PopupAgentSummaryListModel)pValueObj.pObject).pView = _GridView;

                    CreatePopup(typeof(View.Popup.PopupAgentSummaryListView), "", (PopupAgentSummaryListModel)pValueObj.pObject, true, ActionType.INSERT);

                    break;
                #endregion
                case "PopCS_CA_Rolling_Instant":
                    #region PopCS_CA_Rolling_Instant

                    pValueObj.pRecord.ToString();

                    if (((GetAgentSummary_AmountByCurrCodeResult)pValueObj.pRecord).wCurrCode != "HKD")
                        _GridView.Columns.Add(_Col_wRollAmtHKD);
                    ((PopupAgentSummaryListModel)pValueObj.pObject).pView = _GridView;

                    CreatePopup(typeof(View.Popup.PopupAgentSummaryListView), "", (PopupAgentSummaryListModel)pValueObj.pObject, true, ActionType.INSERT);

                    break;
                #endregion
                case "PopGetAgentSummary_RollingAmtDtl":
                    #region PopGetAgentSummary_RollingAmtDtl

                    pValueObj.pRecord.ToString();

                    CreatePopup(typeof(Agent.Popup.View.PopupByCageItemView), "", new ModelBase() { bData = (GetRollingByYearMthRp)pValueObj.pObject, bMsg = "RollingDtl" }, true, ActionType.NONE);
                    break;
                #endregion
                #endregion

                case "PopupDLAgentExpCredit":
                    CreatePopup(typeof(View.Popup.PopupDLAgentExpCreditListView), "",
                       new PopupDLAgentExpCreditListModel() {
                           pView = _GridView,
                           pDataSet = new List<object>(((GetDLAgentExpCreditRp)pValueObj.pObject).wLst),
                           pTitle = Lang.txtDetailInfo,
                           bAgentCodeIn = pValueObj.pValue
                       },
                       true, ActionType.NONE, true);
                    break;

                case "PopBFDrink":



                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(((GetExpenseDtl_BFRp)pValueObj.pObject).wLst),
                        pTitle = Lang.txtDetailInfo
                    });
                    break;

                case "PopEXPDrink":
                    #region "PopEXPDrink"

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(((GetExpenseDtl_EXPRp)pValueObj.pObject).wLst),
                        pTitle = Lang.txtDetailInfo
                    });
                    #endregion "PopEXPDrink"

                    break;

                case "PopCurrMTHDrink":
                    #region "PopCurrMTHDrink"


                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(((GetExpenseDtl_CurrMTHRp)pValueObj.pObject).wLst),
                        pTitle = Lang.txtDetailInfo
                    });

                    #endregion "PopCurrMTHDrink"
                    break;

                case "PopPaymentMethod":
                    CreatePopup(typeof(Agent.Popup.View.PopupByCageItemView),
                                        "",
                                        new ModelBase() { bAgentCodeIn = pValueObj.pValue, bData = (List<GetAgentSummary_PaymentSolutionResult>)pValueObj.pObject },
                                        true,
                                        ActionType.NONE);
                    break;

                case "PopPaymentMethodDtl":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>((List<GetAgentSummary_PaymentSolutionDtlResult>)pValueObj.pObject),
                        pTitle = Lang.txtDetailInfo
                    });
                    break;

                case "PopCS_CI_SO_Amount":

                    #region PopCS_CI_SO_Amount

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo
                    });

                    #endregion PopCS_CI_SO_Amount

                    break;

                case "PopCS_CI_M_Amount":

                    #region PopCS_CI_M_Amount


                    CreatePopup(typeof(View.Popup.PopupAgentSummaryListView), "",
                    new PopupAgentSummaryListModel() {
                        pView = _GridView,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo,
                        pAgentCodeIn = pValueObj.pValue,
                        pYear = DateTime.UtcNow.AddHours(8).Year.ToString(),
                        pMonth = DateTime.UtcNow.AddHours(8).Month.ToString(),
                        pCompNo = 0,
                        pCageCodeIn = "",
                        pCurrCode = "",
                        pLocation = "",
                        pPage = pValueObj.pPage
                    },
                    true, ActionType.INSERT);

                    #endregion PopCS_CI_M_Amount

                    break;

                case "PopCS_CI_CREDITAMT_Amount":

                    #region PopCS_CI_CREDITAMT_Amount

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo
                    });


                    #endregion PopCS_CI_CREDITAMT_Amount

                    break;
            }
            #endregion

            #region Dev Call Popup

            switch (pValueObj.pPage) {
                case "Dev_PopCS_RemarkForAgent":
                case "Dev_PopCS_RemarkForAgentUpLevel":
                    //CreatePopup(typeof(Base.View.Popup.PopupRemarkView), string.Empty,
                    //    new ModelBase() { bData = ((List<Base.BaseService.GetAgentRemarkHisForAgentSummayResult>)pValueObj.pObject).ToArray(), bAgentCodeIn = pValueObj.pValue });
                    CreatePopup_AgentRemark(pValueObj.pValue, ((List<Base.BaseService.GetAgentRemarkHisForAgentSummayResult>)pValueObj.pObject).ToArray());
                    break;

                case "Dev_PopCS_RemarkForAgentUpLevel_AgentSummary":
                    CreatePopup_AgentSummary(pValueObj.pValue);
                    break;

                //已簽額
                case "Dev_PopCS_wRealOutstanding_Sum":
                    CreatePopup_DevTreeList(new PopupDevGridModel() {
                        pCol = _DevGridCol,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo,
                        pKeyFieldName = "wAgentCodeIn",
                        pParentFieldName = "wUpLvlAgentCodeIn"
                    });
                    break;
                //過期
                case "Dev_PopCS_wRealOutstanding_OD_Sum":
                    CreatePopup_DevTreeList(new PopupDevGridModel() {
                        pCol = _DevGridCol,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo,
                        pKeyFieldName = "wAgentCodeIn",
                        pParentFieldName = "wUpLvlAgentCodeIn"
                    });
                    break;
                //未結算
                case "Dev_PopCS_wOutstanding_NSettle":
                    CreatePopup_DevTreeList(new PopupDevGridModel() {
                        pCol = _DevGridCol,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo,
                        pKeyFieldName = "wAgentCodeIn",
                        pParentFieldName = "wUpLvlAgentCodeIn"
                    });
                    break;
                //暫存未取
                case "Dev_PopCS_wOutstanding_Store":
                    CreatePopup_DevTreeList(new PopupDevGridModel() {
                        pCol = _DevGridCol,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo,
                        pKeyFieldName = "wAgentCodeIn",
                        pParentFieldName = "wUpLvlAgentCodeIn"
                    });
                    break;
                case "Dev_PopCS_CI_FREEZE_Amount":
                    #region PopCS_CI_FREEZE_Amount

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo
                    });

                    #endregion PopCS_CI_FREEZE_Amount

                    break;

                case "Dev_PopCS_CI_FREEZE_Amount_p":

                    #region PopCS_CI_FREEZE_Amount_p

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo
                    });

                    #endregion PopCS_CI_FREEZE_Amount_p

                    break;

                case "Dev_PopCS_CI_EXPCREDITAMT_Amount_p":

                    #region PopCS_CI_EXPCREDITAMT_Amount_p

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo
                    });

                    #endregion PopCS_CI_EXPCREDITAMT_Amount_p

                    break;

                case "Dev_PopCS_CI_SO_IOUNotExpired":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo
                    });


                    break;

                case "Dev_PopCS_CI_SO_IOUNotExpired_p":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo
                    });


                    break;

                case "Dev_PopCS_CI_CREDITAMTU_IOUNotExpired":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo
                    });


                    break;

                case "Dev_PopCS_CI_CREDITAMTU_IOUNotExpired_p":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo
                    });


                    break;

                case "Dev_PopCS_CI_CASHTYPECH_IOUNotExpired":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo
                    });


                    break;

                case "Dev_PopCS_CI_SO_IOUExpired":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo
                    });


                    break;

                case "Dev_PopCS_CI_SO_IOUExpired_p":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo
                    });

                    break;

                case "Dev_PopCS_CI_CREDITAMTU_IOUExpired":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo
                    });


                    break;

                case "Dev_PopCS_CI_CREDITAMTU_IOUExpired_p":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo
                    });


                    break;

                case "Dev_PopCS_CI_CASHTYPECH_IOUExpired":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo
                    });


                    break;

                case "Dev_PopCS_CI_SO_IOU":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo
                    });


                    break;

                case "Dev_PopCS_CI_SO_IOU_p":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo
                    });


                    break;

                case "Dev_PopCS_CI_CREDITAMTU_IOU":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo
                    });


                    break;

                case "Dev_PopCS_CI_CREDITAMTU_IOU_p":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo
                    });


                    break;

                case "Dev_PopCS_CI_CASHTYPECH_IOU":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo
                    });

                    break;

                case "Dev_PopCS_CI_FOREIGN_IOUNotExpired":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo
                    });


                    break;

                case "Dev_PopCS_CI_FOREIGN_IOUNotExpired_p":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo
                    });
                    break;

                case "Dev_PopCS_CI_FOREIGN_IOUNotExpired_Loan":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo
                    });
                    break;

                case "Dev_PopCS_CI_FOREIGN_IOUNotExpired_Loan_p":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo
                    });
                    break;

                case "Dev_PopCS_CI_OPERATE_IOUNotExpired":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo
                    });

                    break;

                case "Dev_PopCS_CI_OPERATE_IOUNotExpired_p":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo
                    });


                    break;

                case "Dev_PopCS_CI_OPERATE_IOUNotExpired_Loan":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo
                    });
                    break;

                case "Dev_PopCS_CI_OPERATE_IOUNotExpired_Loan_p":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo
                    });
                    break;

                case "Dev_PopCS_CI_FOREIGN_IOUExpired":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo
                    });

                    break;

                case "Dev_PopCS_CI_FOREIGN_IOUExpired_p":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo
                    });


                    break;
                case "Dev_PopCS_CI_FOREIGN_IOUExpired_Loan":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo
                    });
                    break;

                case "Dev_PopCS_CI_FOREIGN_IOUExpired_Loan_p":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo
                    });
                    break;

                case "Dev_PopCS_CI_OPERATE_IOUExpired":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo
                    });


                    break;

                case "Dev_PopCS_CI_OPERATE_IOUExpired_p":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo
                    });

                    break;
                case "Dev_PopCS_CI_OPERATE_IOUExpired_Loan":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo
                    });
                    break;

                case "Dev_PopCS_CI_OPERATE_IOUExpired_Loan_p":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo
                    });
                    break;

                case "Dev_PopCS_CI_FOREIGN_IOU":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo
                    });

                    break;

                case "Dev_PopCS_CI_FOREIGN_IOU_p":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo
                    });

                    break;
                case "Dev_PopCS_CI_FOREIGN_IOU_Loan":      // Loan
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo
                    });
                    break;
                case "Dev_PopCS_CI_FOREIGN_IOU_Loan_p":      // Loan
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo
                    });
                    break;
                case "Dev_PopCS_CI_FOREIGN_IOU_Store":      // Loan
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo
                    });
                    break;
                case "Dev_PopCS_CI_FOREIGN_IOU_Store_p":      // Loan
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo
                    });
                    break;
                case "Dev_PopCS_CI_FOREIGN_IOU_NSettle":      // Loan
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo
                    });
                    break;
                case "Dev_PopCS_CI_FOREIGN_IOU_NSettle_p":      // Loan
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo
                    });
                    break;

                case "Dev_PopCS_CI_OPERATE_IOU":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo
                    });

                    break;

                case "Dev_PopCS_CI_OPERATE_IOU_p":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo
                    });

                    break;
                case "Dev_PopCS_CI_OPERATE_IOU_Loan":      // Loan
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo
                    });
                    break;
                case "Dev_PopCS_CI_OPERATE_IOU_Loan_p":      // Loan
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo
                    });
                    break;
                case "Dev_PopCS_CI_OPERATE_IOU_Store":      // Loan
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo
                    });
                    break;
                case "Dev_PopCS_CI_OPERATE_IOU_Store_p":      // Loan
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo
                    });
                    break;
                case "Dev_PopCS_CI_OPERATE_IOU_NSettle":      // Loan
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo
                    });
                    break;
                case "Dev_PopCS_CI_OPERATE_IOU_NSettle_p":      // Loan
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo
                    });
                    break;
                case "Dev_PopCS_CI_wTTLIOUPenalty":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo
                    });

                    break;

                case "Dev_PopCS_CI_wTTLIOUPenalty_F":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo
                    });
                    break;

                case "Dev_PopCS_CI_wTTLIOUPenalty_Y":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo
                    });
                    break;

                case "Dev_PopCS_CI_wIOUPenalty":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo
                    });

                    break;
                case "Dev_PopCS_CI_wIOUPenalty_CH"://OP#38950 新增現金M單利息到期日
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo
                    });

                    break;
                case "Dev_PopCS_CI_wTTLIOUPenalty_CH":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo
                    });

                    break;
                case "Dev_PopCS_CI_wIOUPenalty_F":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo
                    });
                    break;

                case "Dev_PopCS_CI_wIOUPenalty_Y":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = (List<object>)pValueObj.pObject,
                        pTitle = Lang.txtDetailInfo
                    });
                    break;
            }

            #endregion
        }

        private void CreatePopup_AgentSummary(string pAgentCodeIn) {
            Messenger.Default.Send(new Base.Model.FunctionMessage {
                pLibraryName = "RollsMary.Agent.dll",
                pNamespace = !string.IsNullOrEmpty(SysInfo.mSysTable.Where(x => x.wItemCode == "IS_SHOW_CRM_DASHBOARD" && x.wType == "SYS" && x.wValue == "Y").Select(s => s.wValue).FirstOrDefault() ?? "") ?
                    "RollsMary.Agent.View.CRMDashboardView" : "RollsMary.Agent.View.AgentSummaryView",
                pRtnToken = "",
                pAuthorized = null,
                pParentTypeKey = TypeKey,
                pCallMethod = CallMethod.Popup,
                IsPopupButton = true,
                pActionType = ActionType.NONE,
                IsPopupAutoLocation = false,
                pScrollBarVisibility = ScrollBarVisibility.Disabled,
                //IsFixedHeight = true, //Fix  Popup 可以跟番果 main page location (dual mon)
                IsPopupFullScreen = true,
                pParam = new ModelBase() { bAgentCodeIn = pAgentCodeIn }
            });
        }


    }



    public class UcPopUpControlObject {

        public string pPage { get; set; }   // (pValue as object[])[0]
        public string pValue { get; set; } // (pValue as object[])[1]
        public object pRecord { get; set; } // (pValue as object[])[2]
        public string pToCurrCode { get; set; }
        public object pObject { get; set; }//for fill any type value



    }


}
