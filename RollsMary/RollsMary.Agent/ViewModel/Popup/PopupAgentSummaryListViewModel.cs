using RollsMary.Agent.AgentService;
using RollsMary.Agent.Service;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Helper.Converters;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;

namespace RollsMary.Agent.ViewModel.Popup {

    public class PopupAgentSummaryListViewModel : ViewModelBase {

        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__UcPagerVM != null) {
                __UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                __UcPagerVM.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupAgentSummaryListViewModel>(TypeKey);
        }

        private AgentRepository __repository = new AgentRepository();
        private Share.Helper.Converters.Amount10kConvertor __converter_10K = new Share.Helper.Converters.Amount10kConvertor();
        private Share.Helper.Converters.OptionConverter __optionConverter = new Share.Helper.Converters.OptionConverter();
        private Share.Helper.Converters.ProperDecimalConverter __decConverter = new Share.Helper.Converters.ProperDecimalConverter();
        private GetAgentSummary_CapitalTran_DtlRp __PopHoldChipRp = new GetAgentSummary_CapitalTran_DtlRp();
        private GetAgentSummary_ChipTran_DtlRp __PopChipTranRp = new GetAgentSummary_ChipTran_DtlRp();
        private GetIOUPenalty_ByMTypeRp __PopIOUPenalty_ByMTypeRp = new GetIOUPenalty_ByMTypeRp();
        private GetRollChkSum_ByCurrCodeRp _PopRollChkSumRp = new GetRollChkSum_ByCurrCodeRp();
        private GetRollChkSum_ByCurrCode_InstantRp _PopRollChkSum_InstantRp = new GetRollChkSum_ByCurrCode_InstantRp();
        private GetChipTranRp _PopChipTranRp = new GetChipTranRp();
        private GetCapitalTranDtl_ByCompRp _PopMthInterestByCompRp = new GetCapitalTranDtl_ByCompRp();
        private GetExpTran_DtlRp __PopExpTranRp = new GetExpTran_DtlRp();
        private GetSunPosExpTranDtlRp __PopSunPosExpTranDtlRp = new GetSunPosExpTranDtlRp();
        private string _paramCurrCode = string.Empty;

        public PopupAgentSummaryListViewModel() {

        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.POPUPLIST;
            ModuleTitle = "";
            TitleName = Lang.txtDetailInfo;

            base.Set_ViewModel();
        }

        public override void Preload() {

            if (ParamIn != null) {
                if (ParamIn is PopupAgentSummaryListModel) {
                    DisplayView = ((PopupAgentSummaryListModel)ParamIn).pView;
                    DataSet = ((PopupAgentSummaryListModel)ParamIn).pDataSet;
                    ModuleTitle = ((PopupAgentSummaryListModel)ParamIn).pTitle;
                    TitleName = ((PopupAgentSummaryListModel)ParamIn).pTitle;
                    Title = ((PopupAgentSummaryListModel)ParamIn).pTitle;
                    pPageName = ((PopupAgentSummaryListModel)ParamIn).pPage;
                    wAgentCodeIn = ((PopupAgentSummaryListModel)ParamIn).pAgentCodeIn;
                    wCompNo = ((PopupAgentSummaryListModel)ParamIn).pCompNo;
                    wCageCodeIn = ((PopupAgentSummaryListModel)ParamIn).pCageCodeIn;
                    wCurrCode = ((PopupAgentSummaryListModel)ParamIn).pCurrCode;
                    wToCurrCode = ((PopupAgentSummaryListModel)ParamIn).pToCurrCode;
                    wYear = ((PopupAgentSummaryListModel)ParamIn).pYear;
                    wMonth = ((PopupAgentSummaryListModel)ParamIn).pMonth;
                    wLocation = ((PopupAgentSummaryListModel)ParamIn).pLocation;
                    WithHiddenPlay= ((PopupAgentSummaryListModel)ParamIn).pWithHiddenPlay;//OP#44927,保密玩
                    RecordCount = DataSet.Count;

                    _paramCurrCode = wCurrCode;
                } else if ((ParamIn.GetType()).Name == "PopupAgentSummaryListModel") {
                    PopupAgentSummaryListModel _result = Share.Utils.CastWithPropertyNames<PopupAgentSummaryListModel>(ParamIn);
                    DisplayView = _result.pView;
                    DataSet = _result.pDataSet;
                    ModuleTitle = _result.pTitle;
                    TitleName = _result.pTitle;
                    Title = _result.pTitle;
                    pPageName = _result.pPage;
                    wAgentCodeIn = _result.pAgentCodeIn;
                    wCompNo = _result.pCompNo;
                    wCageCodeIn = _result.pCageCodeIn;
                    wCurrCode = _result.pCurrCode;
                    wToCurrCode = _result.pToCurrCode;
                    wYear = _result.pYear;
                    wMonth = _result.pMonth;
                    wLocation = _result.pLocation;
                    RecordCount = DataSet.Count;

                    _paramCurrCode = wCurrCode;
                }

                if (DataSet.Count() > 0) {
                    selectedDataSet = DataSet.FirstOrDefault();                    
                }
            }
            Set_CommandEnable(CommandLst.ExportCommand, false);//應為PUPUPLIST這funcitonCd已經有地方用到，而這個界面不需要匯出
            if (string.IsNullOrEmpty(wCurrCode))
                VisSubHeader = Visibility.Visible;
            else
                VisSubHeader = Visibility.Collapsed;
            InitDetailCol();
            LoadDetail();
            base.Preload();
        }

        private void InitDetailCol() {
            GridViewColumn _Col_wCompName = new GridViewColumn { Header = Lang.wComp, DisplayMemberBinding = new Binding("wCompName") };
            GridViewColumn _Col_wCompCName = new GridViewColumn { Header = Lang.wComp, DisplayMemberBinding = new Binding("wCompCName") };
            GridViewColumn _Col_wDepositor = new GridViewColumn { Header = Lang.wDepositor, DisplayMemberBinding = new Binding("wDepositor") };
            GridViewColumn _Col_wCurDateTime = new GridViewColumn { Header = Lang.wCurDateTime, DisplayMemberBinding = new Binding("wCurDateTime") { StringFormat = ConstantString.STR_DATETIME } };
            GridViewColumn _Col_wTranType_Chip = new GridViewColumn { Header = Lang.wType, DisplayMemberBinding = new Binding("wTranType") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.ChipTranTypeLst.Options } };
            GridViewColumn _Col_wCurrCode = new GridViewColumn { Header = Lang.global_txtCurrCode, DisplayMemberBinding = new Binding("wCurrCode") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.CurrCodeLst.Options } };
            GridViewColumn _Col_wToCurrCode = new GridViewColumn { Header = Lang.global_txtExchangeCurrCode, DisplayMemberBinding = new Binding("wToCurrCode") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.CurrCodeLst.Options } };
            GridViewColumn _Col_wStoreType = new GridViewColumn { Header = Lang.txtBChipStoreType, DisplayMemberBinding = new Binding("wStoreType") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.ChipStoreTypeLst.Options_ALL } };
            GridViewColumn _Col_wChipStoreType = new GridViewColumn { Header = Lang.txtBChipStoreType, DisplayMemberBinding = new Binding("wChipStoreType") };
            GridViewColumn _Col_wChipSource = new GridViewColumn { Header = Lang.wSourceOfFund, DisplayMemberBinding = new Binding("wStoreType") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.ChipStoreTypeLst.Options_FundSource } };

            GridViewColumn _Col_wCashChip = new GridViewColumn { Header = Lang.wCashChip_Tenk, DisplayMemberBinding = new Binding("wCashChip") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wGrpTotAmt_Cash = new GridViewColumn { Header = Lang.wCashChip_ToNew_Tenk, DisplayMemberBinding = new Binding("wGrpTotAmt_Cash") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wLocGrpTotAmt_Cash = new GridViewColumn { Header = Lang.txtCRMCountry + Lang.wCashChip_ToNew_Tenk, DisplayMemberBinding = new Binding("wLocGrpTotAmt_Cash") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wCageCName = new GridViewColumn { Header = Lang.wComp, DisplayMemberBinding = new Binding("wCageCName") };

            GridViewColumn _Col_wRemark = new GridViewColumn { Header = Lang.wRemark, CellTemplate = Application.Current.FindResource("Template_Remark") as DataTemplate };
            GridViewColumn _Col_wSysRemark = new GridViewColumn { Header = Lang.wInternalRemark, CellTemplate = Application.Current.FindResource("Template_SysRemark") as DataTemplate };
            GridViewColumn _Col_wDate = new GridViewColumn { Header = Lang.global_txtInputDate, DisplayMemberBinding = new Binding("wDate") { StringFormat = ConstantString.STR_DATE } };
            GridViewColumn _Col_wUpdByCName = new GridViewColumn { Header = Lang.wUpdBy, DisplayMemberBinding = new Binding("wUpdByCName") };
            GridViewColumn _Col_wDept = new GridViewColumn { Header = Lang.wDept, DisplayMemberBinding = new Binding("wDept") };
            GridViewColumn _Col_wTotSetAmt_Cash = new GridViewColumn { Header = Lang.wCageBalance, DisplayMemberBinding = new Binding("wTotSetAmt_Cash") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };

            GridViewColumn _Col_wAgentCode = new GridViewColumn { Header = Lang.global_txtAgent, CellTemplate = Application.Current.FindResource("Template_AgentCode") as DataTemplate };
            GridViewColumn _Col_wAgentCName = new GridViewColumn { Header = Lang.global_txtCName, DisplayMemberBinding = new Binding("wAgentCName") };
            GridViewColumn _Col_wRefNo_Text = new GridViewColumn { Header = Lang.wRefNo, DisplayMemberBinding = new Binding("wRefNo") };
            GridViewColumn _Col_wAmount_CashChip = new GridViewColumn { Header = Lang.wCashChip_Tenk, DisplayMemberBinding = new Binding("wAmount") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };

            GridViewColumn _Col_wRefNo = new GridViewColumn { Header = Lang.wRefNo, CellTemplate = Application.Current.FindResource("Template_IOURefNo") as DataTemplate };
            GridViewColumn _Col_wOutstandAmt = new GridViewColumn { Header = Lang.wPendingAmount, DisplayMemberBinding = new Binding("wOutstandAmt") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wOutstandAmtHKD = new GridViewColumn { Header = Lang.wOutstandAmountHKD, DisplayMemberBinding = new Binding("wOutstandAmtHKD") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };

            GridViewColumn _Col_wChipCode = new GridViewColumn { Header = Lang.global_txtChip, DisplayMemberBinding = new Binding("wChipCode") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.ChipCodeOptLst.Options } };
            GridViewColumn _Col_wCashRollS = new GridViewColumn { Header = Lang.wCashRollS_10k, DisplayMemberBinding = new Binding("wCashRollS") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wCashRollC = new GridViewColumn { Header = Lang.wCashRollC_10k, DisplayMemberBinding = new Binding("wCashRollC") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wIOURoll = new GridViewColumn { Header = Lang.wIOURoll_10k, DisplayMemberBinding = new Binding("wIOURoll") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wCIOURoll = new GridViewColumn { Header = Lang.wCIOURoll_10k, DisplayMemberBinding = new Binding("wCIOURoll") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wCashRollMI = new GridViewColumn { Header = Lang.wCashRollMI_10k, DisplayMemberBinding = new Binding("wCashRollMI") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };

            GridViewColumn _Col_wTotRollAmt = new GridViewColumn { Header = Lang.wTotRollAmt_10k, DisplayMemberBinding = new Binding("wTotRollAmt") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wDailyBal = new GridViewColumn { Header = Lang.wDailyBal, DisplayMemberBinding = new Binding("wDailyBal") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wMthBal = new GridViewColumn { Header = Lang.wMthBal, DisplayMemberBinding = new Binding("wMthBal") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wCageDailyBal = new GridViewColumn { Header = Lang.wCageDailyBal, DisplayMemberBinding = new Binding("wCageDailyBal") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wCageMthBal = new GridViewColumn { Header = Lang.wCageMthBal, DisplayMemberBinding = new Binding("wCageMthBal") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };

            GridViewColumn _Col_wDayIssueInterest = new GridViewColumn { Header = Lang.txtIssueInterestDate, DisplayMemberBinding = new Binding("wDayIssueInterest") };
            GridViewColumn _Col_wMthInterestAmt = new GridViewColumn { Header = Lang.wMthInterestAmt, DisplayMemberBinding = new Binding("wAmount") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wAmountRatedTo = new GridViewColumn { Header = Lang.wAmountRatedTo10K, DisplayMemberBinding = new Binding("wAmountRatedTo") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wUpdDt = new GridViewColumn { Header = Lang.wUpdDt, DisplayMemberBinding = new Binding("wUpdDt") { StringFormat = ConstantString.STR_DATETIME } };

            DataTemplate _dt = new DataTemplate();
            FrameworkElementFactory factory = new FrameworkElementFactory(typeof(CheckBox));
            factory.SetBinding(CheckBox.IsCheckedProperty, new Binding("wIsSysTran") { Converter = new BoolYNConverter() { } });
            factory.SetValue(CheckBox.IsEnabledProperty, false);
            _dt.VisualTree = factory;
            GridViewColumn _Col_wIsSysTran = new GridViewColumn { Header = Lang.global_txtIsSystemProcess, CellTemplate = _dt };


            GridViewColumn _Col_wCustName = new GridViewColumn { Header = Lang.global_txtCustName, DisplayMemberBinding = new Binding("wCustName") };
            GridViewColumn _Col_wAuthorizer_CRM = new GridViewColumn { Header = Lang.wAuthorizer_CRM, DisplayMemberBinding = new Binding("wAuthorizer_CRM") };
            GridViewColumn _Col_wShopName = new GridViewColumn { Header = Lang.wShopName, DisplayMemberBinding = new Binding("wShopName") };
            GridViewColumn _Col_wProductDetail = new GridViewColumn { Header = Lang.wProductDetail, DisplayMemberBinding = new Binding("wProductDetail") };
            GridViewColumn _Col_wCurCode = new GridViewColumn { Header = Lang.global_txtCurrCode, DisplayMemberBinding = new Binding("wCurCode") { Converter = __optionConverter, ConverterParameter = CurrCodeLst.Options } };
            GridViewColumn _Col_wAmount = new GridViewColumn { Header = Lang.Amount, DisplayMemberBinding = new Binding("wAmount") { Converter = __decConverter, ConverterParameter = "N2" } };
            GridViewColumn _Col_wAmountHKD = new GridViewColumn { Header = Lang.txtAmountToHKD, DisplayMemberBinding = new Binding("wAmountHKD") { Converter = __decConverter, ConverterParameter = "N2" } };
            GridViewColumn _Col_wSettleAmt_CurMthEnd_Inst = new GridViewColumn { Header = Lang.txtCurrentSettleAmt_MthEnd_Inst, DisplayMemberBinding = new Binding("wSettleAmt_CurMthEnd_Inst") { Converter = __converter_10K, StringFormat = ConstantString.STR_AMT_FORMAT } };
            GridViewColumn _Col_wExpType = new GridViewColumn { Header = Lang.global_txtExpType, DisplayMemberBinding = new Binding("wExpType") { Converter = __optionConverter, ConverterParameter = ExpTypeLst.Options } };
            GridViewColumn _Col_wRemark_Instant = new GridViewColumn { Header = Lang.txtMthEndInstantDtl, DisplayMemberBinding = new Binding("wRemark_Instant") };
            GridViewColumn _Col_wProductCategory = new GridViewColumn { Header = Lang.wProductCategory, DisplayMemberBinding = new Binding("wProductCategory") };
            GridViewColumn _Col_wExpCategory = new GridViewColumn { Header = Lang.wExpCategory, DisplayMemberBinding = new Binding("wExpCategory") { Converter = __optionConverter, ConverterParameter = ExpCategoryOptLst.Options } };


            DisplayView_Detail = new GridView();
            switch (pPageName) {
                case "PopGetExpTranByAgentCage_Int":
                case "PopGetExpTranByAgentCage_Ext":
                    DisplayView_Detail.Columns.Add(_Col_wCurDateTime);
                    DisplayView_Detail.Columns.Add(_Col_wCompCName);
                    DisplayView_Detail.Columns.Add(_Col_wCustName);
                    DisplayView_Detail.Columns.Add(_Col_wAuthorizer_CRM);
                    DisplayView_Detail.Columns.Add(_Col_wShopName);
                    DisplayView_Detail.Columns.Add(_Col_wProductDetail);
                    DisplayView_Detail.Columns.Add(_Col_wCurCode);
                    DisplayView_Detail.Columns.Add(_Col_wAmount);
                    DisplayView_Detail.Columns.Add(_Col_wAmountHKD);
                    DisplayView_Detail.Columns.Add(_Col_wSettleAmt_CurMthEnd_Inst);
                    DisplayView_Detail.Columns.Add(_Col_wRemark);
                    DisplayView_Detail.Columns.Add(_Col_wExpType);
                    DisplayView_Detail.Columns.Add(_Col_wRemark_Instant);
                    DisplayView_Detail.Columns.Add(_Col_wProductCategory);
                    DisplayView_Detail.Columns.Add(_Col_wExpCategory);

                    break;
                case "PopGetSunPosExpTranSummaryByAgentCage_Int":
                case "PopGetSunPosExpTranSummaryByAgentCage_Ext":
                    DisplayView_Detail.Columns.Add(_Col_wCurDateTime);
                    DisplayView_Detail.Columns.Add(_Col_wCompCName);
                    DisplayView_Detail.Columns.Add(_Col_wCurCode);
                    DisplayView_Detail.Columns.Add(_Col_wAmount);
                    DisplayView_Detail.Columns.Add(_Col_wAmountHKD);
                    DisplayView_Detail.Columns.Add(_Col_wRemark);
                    DisplayView_Detail.Columns.Add(_Col_wExpType);
                    break;
                case "PopCS_CA_ChipTranB":
                    //DisplayView_Detail.Columns.Add(_Col_wCompCName);
                    DisplayView_Detail.Columns.Add(_Col_wCageCName);
                    DisplayView_Detail.Columns.Add(_Col_wCurDateTime);
                    DisplayView_Detail.Columns.Add(_Col_wDepositor);
                    DisplayView_Detail.Columns.Add(_Col_wTranType_Chip);
                    //DisplayView_Detail.Columns.Add(_Col_wStoreType);
                    DisplayView_Detail.Columns.Add(_Col_wChipStoreType);
                    DisplayView_Detail.Columns.Add(_Col_wChipSource);
                    DisplayView_Detail.Columns.Add(_Col_wCurrCode);
                    DisplayView_Detail.Columns.Add(_Col_wCashChip);
                    if (wCompNo != 0)
                        DisplayView_Detail.Columns.Add(_Col_wTotSetAmt_Cash);
                    if (!string.IsNullOrEmpty(wCurrCode) && wCurrCode != " ") {
                        if (string.IsNullOrEmpty(wLocation))
                            DisplayView_Detail.Columns.Add(_Col_wGrpTotAmt_Cash);
                        else
                            DisplayView_Detail.Columns.Add(_Col_wLocGrpTotAmt_Cash);
                    }
                    DisplayView_Detail.Columns.Add(_Col_wIsSysTran);
                    DisplayView_Detail.Columns.Add(_Col_wRemark);

                    if (!LoginInfo.wIsDICJ) {
                        DisplayView_Detail.Columns.Add(_Col_wSysRemark);
                    }                    
                    DisplayView_Detail.Columns.Add(_Col_wDate);
                    DisplayView_Detail.Columns.Add(_Col_wUpdByCName);

                    VisDepositType = Visibility.Visible;

                    break;
                case "PopCS_CA_Chip_Discount":
                    DisplayView_Detail.Columns.Add(_Col_wCageCName);
                    DisplayView_Detail.Columns.Add(_Col_wCurDateTime);
                    DisplayView_Detail.Columns.Add(_Col_wDepositor);
                    DisplayView_Detail.Columns.Add(_Col_wTranType_Chip);
                    DisplayView_Detail.Columns.Add(_Col_wChipStoreType);
                    DisplayView_Detail.Columns.Add(_Col_wChipSource);
                    DisplayView_Detail.Columns.Add(_Col_wCurrCode);
                    DisplayView_Detail.Columns.Add(_Col_wCashChip);

                    DisplayView_Detail.Columns.Add(_Col_wIsSysTran);
                    DisplayView_Detail.Columns.Add(_Col_wRemark);
                    if (!LoginInfo.wIsDICJ) {
                        DisplayView_Detail.Columns.Add(_Col_wSysRemark);
                    }
                    DisplayView_Detail.Columns.Add(_Col_wDate);
                    DisplayView_Detail.Columns.Add(_Col_wUpdByCName);
                    DisplayView_Detail.Columns.Add(_Col_wDept);

                    break;
                case "PopCS_CA_HoldChipAmt":
                    //DisplayView_Detail.Columns.Add(_Col_wCompCName);
                    DisplayView_Detail.Columns.Add(_Col_wCageCName);
                    DisplayView_Detail.Columns.Add(_Col_wCurDateTime);
                    DisplayView_Detail.Columns.Add(_Col_wAgentCode);
                    DisplayView_Detail.Columns.Add(_Col_wAgentCName);
                    DisplayView_Detail.Columns.Add(_Col_wRefNo_Text);
                    DisplayView_Detail.Columns.Add(_Col_wDepositor);
                    DisplayView_Detail.Columns.Add(_Col_wTranType_Chip);
                    DisplayView_Detail.Columns.Add(_Col_wCurrCode);
                    DisplayView_Detail.Columns.Add(_Col_wAmount_CashChip);
                    DisplayView_Detail.Columns.Add(_Col_wRemark);
                    if (!LoginInfo.wIsDICJ) {
                        DisplayView_Detail.Columns.Add(_Col_wSysRemark);
                    }
                    DisplayView_Detail.Columns.Add(_Col_wDate);
                    DisplayView_Detail.Columns.Add(_Col_wUpdByCName);
                    DisplayView_Detail.Columns.Add(_Col_wDept);

                    break;
                case "PopCS_CA_IOUPenalty":
                    //DisplayView_Detail.Columns.Add(_Col_wCompCName);
                    DisplayView_Detail.Columns.Add(_Col_wCageCName);
                    DisplayView_Detail.Columns.Add(_Col_wRefNo);
                    DisplayView_Detail.Columns.Add(_Col_wCurrCode);
                    DisplayView_Detail.Columns.Add(_Col_wOutstandAmt);
                    DisplayView_Detail.Columns.Add(_Col_wOutstandAmtHKD);
                    break;

                case "PopCS_CA_Rolling":
                    //DisplayView_Detail.Columns.Add(_Col_wCompName);
                    DisplayView_Detail.Columns.Add(_Col_wCageCName);
                    DisplayView_Detail.Columns.Add(_Col_wCurDateTime);
                    DisplayView_Detail.Columns.Add(_Col_wAgentCode);
                    DisplayView_Detail.Columns.Add(_Col_wAgentCName);
                    DisplayView_Detail.Columns.Add(_Col_wChipCode);
                    DisplayView_Detail.Columns.Add(_Col_wCurrCode);
                    DisplayView_Detail.Columns.Add(_Col_wCashRollS);
                    DisplayView_Detail.Columns.Add(_Col_wCashRollC);
                    DisplayView_Detail.Columns.Add(_Col_wIOURoll);
                    DisplayView_Detail.Columns.Add(_Col_wCIOURoll);
                    DisplayView_Detail.Columns.Add(_Col_wCashRollMI);
                    DisplayView_Detail.Columns.Add(_Col_wTotRollAmt);
                    if (wCompNo != 0) {
                        DisplayView_Detail.Columns.Add(_Col_wCageDailyBal);
                        DisplayView_Detail.Columns.Add(_Col_wCageMthBal);
                    } else {
                        DisplayView_Detail.Columns.Add(_Col_wDailyBal);
                        DisplayView_Detail.Columns.Add(_Col_wMthBal);
                    }
                    DisplayView_Detail.Columns.Add(_Col_wUpdByCName);
                    break;
                case "PopCS_CA_Rolling_Instant":
                    //DisplayView_Detail.Columns.Add(_Col_wCompName);
                    DisplayView_Detail.Columns.Add(_Col_wCageCName);
                    DisplayView_Detail.Columns.Add(_Col_wCurDateTime);
                    DisplayView_Detail.Columns.Add(_Col_wAgentCode);
                    DisplayView_Detail.Columns.Add(_Col_wAgentCName);
                    DisplayView_Detail.Columns.Add(_Col_wChipCode);
                    DisplayView_Detail.Columns.Add(_Col_wCurrCode);
                    DisplayView_Detail.Columns.Add(_Col_wCashRollC);
                    DisplayView_Detail.Columns.Add(_Col_wCashRollS);
                    DisplayView_Detail.Columns.Add(_Col_wIOURoll);
                    DisplayView_Detail.Columns.Add(_Col_wCIOURoll);
                    DisplayView_Detail.Columns.Add(_Col_wCashRollMI);
                    DisplayView_Detail.Columns.Add(_Col_wTotRollAmt);
                    DisplayView_Detail.Columns.Add(_Col_wUpdByCName);
                    break;

                case "PopCS_CA_ChipTranI":
                    //DisplayView_Detail.Columns.Add(_Col_wCompCName);
                    DisplayView_Detail.Columns.Add(_Col_wCageCName);
                    DisplayView_Detail.Columns.Add(_Col_wCurDateTime);
                    DisplayView_Detail.Columns.Add(_Col_wRefNo_Text);
                    DisplayView_Detail.Columns.Add(_Col_wDepositor);
                    DisplayView_Detail.Columns.Add(_Col_wTranType_Chip);
                    DisplayView_Detail.Columns.Add(_Col_wCurrCode);
                    DisplayView_Detail.Columns.Add(_Col_wCashChip);
                    DisplayView_Detail.Columns.Add(_Col_wRemark);

                    if (!LoginInfo.wIsDICJ) {
                        DisplayView_Detail.Columns.Add(_Col_wSysRemark);
                    }
                    DisplayView_Detail.Columns.Add(_Col_wDate);
                    DisplayView_Detail.Columns.Add(_Col_wUpdByCName);
                    break;

                case "PopCS_CI_M_Amount":
                    // DisplayView_Detail.Columns.Add(_Col_wCompCName);
                    DisplayView_Detail.Columns.Add(_Col_wCageCName);
                    DisplayView_Detail.Columns.Add(_Col_wAgentCode);
                    DisplayView_Detail.Columns.Add(_Col_wRefNo_Text);
                    DisplayView_Detail.Columns.Add(_Col_wAgentCName);
                    DisplayView_Detail.Columns.Add(_Col_wDayIssueInterest);
                    DisplayView_Detail.Columns.Add(_Col_wCurrCode);
                    DisplayView_Detail.Columns.Add(_Col_wMthInterestAmt);
                    DisplayView_Detail.Columns.Add(_Col_wToCurrCode);
                    DisplayView_Detail.Columns.Add(_Col_wAmountRatedTo);
                    DisplayView_Detail.Columns.Add(_Col_wRemark);
                    if (!LoginInfo.wIsDICJ) {
                        DisplayView_Detail.Columns.Add(_Col_wSysRemark);
                    }
                    DisplayView_Detail.Columns.Add(_Col_wUpdDt);
                    DisplayView_Detail.Columns.Add(_Col_wUpdByCName);
                    break;
            }
        }


        private object __selectedDataSet;
        public object selectedDataSet {
            get { return __selectedDataSet; }
            set {
                Set(() => selectedDataSet, ref __selectedDataSet, value);
                //Run_ResetCommand();
                if (selectedDataSet != null) {
                    switch (pPageName) {
                        case "PopGetExpTranByAgentCage_Int":
                        case "PopGetExpTranByAgentCage_Ext":
                            if ((selectedDataSet is GetExpTranSummaryByAgentCageResult)) {
                                wCompNo = (int)((GetExpTranSummaryByAgentCageResult)selectedDataSet).wCompNo;
                                wCurrCode = _paramCurrCode != "" ? wCurrCode : ((GetExpTranSummaryByAgentCageResult)selectedDataSet).wCurCode;
                                InitDetailCol();
                                __UcPagerVM.PageNum = 1;
                                //LoadDetail();
                            } else if (selectedDataSet.GetType().Name == "GetExpTranSummaryByAgentCageResult") {
                                GetExpTranSummaryByAgentCageResult _result = Share.Utils.CastWithPropertyNames<GetExpTranSummaryByAgentCageResult>(selectedDataSet);
                                wCompNo = (int)_result.wCompNo;
                                wCurrCode = _result.wCurCode;
                                InitDetailCol();
                                __UcPagerVM.PageNum = 1;
                                //LoadDetail();
                            }
                            break;
                        case "PopGetSunPosExpTranSummaryByAgentCage_Int":
                        case "PopGetSunPosExpTranSummaryByAgentCage_Ext":
                            if ((selectedDataSet is GetSunPosExpTranSummaryByAgentCageResult)) {
                                wCompNo = (int)((GetSunPosExpTranSummaryByAgentCageResult)selectedDataSet).wCompNo;
                                wCurrCode = _paramCurrCode != "" ? wCurrCode : ((GetSunPosExpTranSummaryByAgentCageResult)selectedDataSet).wCurCode;
                                InitDetailCol();
                                __UcPagerVM.PageNum = 1;
                            } else if (selectedDataSet.GetType().Name == "GetSunPosExpTranSummaryByAgentCageResult") {
                                GetSunPosExpTranSummaryByAgentCageResult _result = Share.Utils.CastWithPropertyNames<GetSunPosExpTranSummaryByAgentCageResult>(selectedDataSet);
                                wCompNo = (int)_result.wCompNo;
                                wCurrCode = _result.wCurCode;
                                InitDetailCol();
                                __UcPagerVM.PageNum = 1;
                            }
                            break;
                        case "PopCS_CA_ChipTranB":
                            if ((selectedDataSet is GetAgentSummary_BAmountByCurrCodeResult)) {
                                wCompNo = (int)((GetAgentSummary_BAmountByCurrCodeResult)selectedDataSet).wCompNo;
                                wCurrCode = _paramCurrCode != "" ? wCurrCode : ((GetAgentSummary_BAmountByCurrCodeResult)selectedDataSet).wCurrCode;
                                wCageCodeIn = ((GetAgentSummary_BAmountByCurrCodeResult)selectedDataSet).wCageCodeIn;

                                wChip_S_Cash = ((GetAgentSummary_BAmountByCurrCodeResult)selectedDataSet).wBChip_S_Cash ?? 0;
                                wChip_S_CashChip = ((GetAgentSummary_BAmountByCurrCodeResult)selectedDataSet).wBChip_S_CashChip ?? 0;
                                wChip_S_Cheque = ((GetAgentSummary_BAmountByCurrCodeResult)selectedDataSet).wBChip_S_Cheque ?? 0;
                                wChip_W_Comm = ((GetAgentSummary_BAmountByCurrCodeResult)selectedDataSet).wBChip_W_Comm ?? 0;
                                wChip_W_Remittance = ((GetAgentSummary_BAmountByCurrCodeResult)selectedDataSet).wBChip_W_Remittance ?? 0;
                                wChip_W_Win = ((GetAgentSummary_BAmountByCurrCodeResult)selectedDataSet).wBChip_W_Win ?? 0;

                                InitDetailCol();
                                __UcPagerVM.PageNum = 1;
                                //LoadDetail();
                            } else if (selectedDataSet.GetType().Name == "GetAgentSummary_BAmountByCurrCodeResult") {
                                GetAgentSummary_BAmountByCurrCodeResult _result = Share.Utils.CastWithPropertyNames<GetAgentSummary_BAmountByCurrCodeResult>(selectedDataSet);
                                wCompNo = (int)_result.wCompNo;
                                wCurrCode = _result.wCurrCode;
                                wCageCodeIn = _result.wCageCodeIn;

                                wChip_S_Cash = _result.wBChip_S_Cash ?? 0;
                                wChip_S_CashChip = _result.wBChip_S_CashChip ?? 0;
                                wChip_S_Cheque = _result.wBChip_S_Cheque ?? 0;
                                wChip_W_Comm = _result.wBChip_W_Comm ?? 0;
                                wChip_W_Remittance = _result.wBChip_W_Remittance ?? 0;
                                wChip_W_Win = _result.wBChip_Win ?? 0;

                                InitDetailCol();
                                __UcPagerVM.PageNum = 1;
                                //LoadDetail();
                            }
                            break;
                        case "PopCS_CA_Chip_Discount":
                            if ((selectedDataSet is GetAgentSummary_BAmountByCurrCodeResult)) {
                                wCompNo = (int)((GetAgentSummary_BAmountByCurrCodeResult)selectedDataSet).wCompNo;
                                wCurrCode = ((GetAgentSummary_BAmountByCurrCodeResult)selectedDataSet).wCurrCode;
                                wCageCodeIn = ((GetAgentSummary_BAmountByCurrCodeResult)selectedDataSet).wCageCodeIn;


                                InitDetailCol();
                                __UcPagerVM.PageNum = 1;

                            } else if (selectedDataSet.GetType().Name == "GetAgentSummary_BAmountByCurrCodeResult") {
                                GetAgentSummary_BAmountByCurrCodeResult _result = Share.Utils.CastWithPropertyNames<GetAgentSummary_BAmountByCurrCodeResult>(selectedDataSet);
                                wCompNo = (int)_result.wCompNo;
                                wCurrCode = _result.wCurrCode;
                                wCageCodeIn = _result.wCageCodeIn;


                                InitDetailCol();
                                __UcPagerVM.PageNum = 1;
                            }
                            break;
                        case "PopCS_CA_HoldChipAmt":
                            if ((selectedDataSet is GetAgentSummary_BAmountByCurrCodeResult)) {
                                wCompNo = (int)((GetAgentSummary_HoldChipAmtByCurrCodeResult)selectedDataSet).wCompNo;
                                wCurrCode = _paramCurrCode != "" ? wCurrCode : ((GetAgentSummary_HoldChipAmtByCurrCodeResult)selectedDataSet).wCurrCode;
                                wCageCodeIn = ((GetAgentSummary_HoldChipAmtByCurrCodeResult)selectedDataSet).wCageCodeIn;

                                InitDetailCol();
                                __UcPagerVM.PageNum = 1;
                                //LoadDetail();
                            } else if (selectedDataSet.GetType().Name == "GetAgentSummary_HoldChipAmtByCurrCodeResult") {
                                GetAgentSummary_BAmountByCurrCodeResult _result = Share.Utils.CastWithPropertyNames<GetAgentSummary_BAmountByCurrCodeResult>(selectedDataSet);
                                wCompNo = (int)_result.wCompNo;
                                wCageCodeIn = _result.wCageCodeIn;
                                wCurrCode = _result.wCurrCode;

                                InitDetailCol();
                                __UcPagerVM.PageNum = 1;
                                //LoadDetail();
                            }
                            break;
                        case "PopCS_CA_IOUPenalty":
                            //wCurrCode = ((GetIOUPenalty_Grp_AgentTypeResult)selectedDataSet).wCurrCode;
                            wMType = ((GetIOUPenalty_Grp_AgentTypeResult)selectedDataSet).wMType;
                            if (wMType == "ALL")
                                wMType = "";
                            InitDetailCol();
                            __UcPagerVM.PageNum = 1;
                            //LoadDetail();
                            break;

                        case "PopCS_CA_Rolling":
                            wCompNo = (int)((GetAgentSummary_RollingAmtByCompResult)selectedDataSet).wCompNo;

                            wCurrCode = _paramCurrCode != "" ? wCurrCode : ((GetAgentSummary_RollingAmtByCompResult)selectedDataSet).wCurrCode;
                            wChipCode = ((GetAgentSummary_RollingAmtByCompResult)selectedDataSet).wChipCode;
                            wCageCodeIn = ((GetAgentSummary_RollingAmtByCompResult)selectedDataSet).wCageCodeIn;
                            InitDetailCol();
                            __UcPagerVM.PageNum = 1;

                            break;

                        case "PopCS_CA_Rolling_Instant":
                            wCompNo = (int)((GetAgentSummary_RollingAmtByComp_InstantResult)selectedDataSet).wCompNo;
                            wCurrCode = _paramCurrCode != "" ? wCurrCode : ((GetAgentSummary_RollingAmtByComp_InstantResult)selectedDataSet).wCurrCode;
                            wChipCode = ((GetAgentSummary_RollingAmtByComp_InstantResult)selectedDataSet).wChipCode;
                            wCageCodeIn = ((GetAgentSummary_RollingAmtByComp_InstantResult)selectedDataSet).wCageCodeIn;
                            InitDetailCol();
                            __UcPagerVM.PageNum = 1;

                            break;

                        case "PopCS_CA_ChipTranI":
                            wCompNo = (int)((GetChipTranByCompResult)selectedDataSet).wCompNo;
                            wCurrCode = _paramCurrCode != "" ? wCurrCode : ((GetChipTranByCompResult)selectedDataSet).wCurrCode;
                            wCageCodeIn = ((GetChipTranByCompResult)selectedDataSet).wCageCodeIn;

                            InitDetailCol();
                            __UcPagerVM.PageNum = 1;
                            break;

                        case "PopCS_CI_M_Amount":
                            wCompNo = (int)((GetAgentSummary_MthInterestByCompResult)selectedDataSet).wCompNo;
                            wCurrCode = _paramCurrCode != "" ? wCurrCode : ((GetAgentSummary_MthInterestByCompResult)selectedDataSet).wCurrCode;
                            wCageCodeIn = ((GetAgentSummary_MthInterestByCompResult)selectedDataSet).wCageCodeIn;
                            wToCurrCode = ((GetAgentSummary_MthInterestByCompResult)selectedDataSet).wToCurrCode;
                            InitDetailCol();
                            __UcPagerVM.PageNum = 1;
                            break;
                    }
                }
            }
        }

        private async void LoadDetail() {
            IsBusy = true;
            switch (pPageName) {
                case "PopGetExpTranByAgentCage_Int":
                case "PopGetExpTranByAgentCage_Ext":
                    VisShowInternalTran = Visibility.Collapsed;
                    __PopExpTranRp =
                      await __repository.GetExpTran_DtlTask(new GetExpTran_DtlRt() {
                          pAgentCodeIn = wAgentCodeIn,
                          pCompNo = wCompNo,
                          pCurCode = wCurrCode,
                          pCardCodeIn = ((PopupAgentSummaryListModel)ParamIn).pCardCodeIn,
                          pYearMth = ((PopupAgentSummaryListModel)ParamIn).pYearMth,
                          pExpGroup = ((PopupAgentSummaryListModel)ParamIn).pExpGroup,
                          pExpType = ((PopupAgentSummaryListModel)ParamIn).pExpType,
                          pLineGrp = LoginInfo.wLineGrp,
                          bPageNum = __UcPagerVM.PageNum,
                          bPageSize = __UcPagerVM.PageSize,
                          pLocationGrp = "",
                          pCageCodeIn = "",
                          pExcludePrePayCard = "",

                      });
                    if (__PopExpTranRp.msg == "OK") {
                        if (__PopExpTranRp.wRecordCount > 0) {
                            DataSet_Detail = new List<object>(__PopExpTranRp.wLst);
                            __UcPagerVM.RecordCount = __PopExpTranRp.wLst[0].wRecordCount;
                            DetailRecordCount = __UcPagerVM.RecordCount;
                        } else {
                            DetailRecordCount = 0;
                            DataSet_Detail = new List<object>();
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + __PopExpTranRp.msg);
                    }
                    break;
                case "PopGetSunPosExpTranSummaryByAgentCage_Int":
                case "PopGetSunPosExpTranSummaryByAgentCage_Ext":
                    VisShowInternalTran = Visibility.Collapsed;
                    __PopSunPosExpTranDtlRp =
                      await __repository.GetSunPosExpTranDtl(new GetSunPosExpTranDtlRt() {
                          pAgentCodeIn = wAgentCodeIn,
                          pAgentCodeIn_Auth = ((PopupAgentSummaryListModel)ParamIn).pAgentCodeIn_Auth,
                          pYearMth = ((PopupAgentSummaryListModel)ParamIn).pYearMth,
                          pExpType = ((PopupAgentSummaryListModel)ParamIn).pExpType,
                          pLineGrp = LoginInfo.wLineGrp,
                          pCompNo = wCompNo,
                          pCurrCode = wCurrCode,
                          bPageNum = __UcPagerVM.PageNum,
                          bPageSize = __UcPagerVM.PageSize,

                      });
                    if (__PopSunPosExpTranDtlRp.msg == "OK") {
                        if (__PopSunPosExpTranDtlRp.wRecordCount > 0) {
                            DataSet_Detail = new List<object>(__PopSunPosExpTranDtlRp.wLst);
                            __UcPagerVM.RecordCount = __PopSunPosExpTranDtlRp.wLst.Select(s=>s.wRecordCount).FirstOrDefault() ?? 0;
                            DetailRecordCount = __UcPagerVM.RecordCount;
                        } else {
                            DetailRecordCount = 0;
                            DataSet_Detail = new List<object>();
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + __PopSunPosExpTranDtlRp.msg);
                    }
                    break;
                case "PopCS_CA_ChipTranB":
                    __PopChipTranRp =
                      await __repository.GetAgentSummary_ChipTran_DtlAsync(new GetAgentSummary_ChipTran_DtlRt() {
                          pAgentCodeIn = wAgentCodeIn,
                          pCompNo = wCompNo == 0 ? (((PopupAgentSummaryListModel)ParamIn).pCompNo) : wCompNo,
                          pCageCodeIn = wCageCodeIn == "" ? (((PopupAgentSummaryListModel)ParamIn).pCageCodeIn) : wCageCodeIn,
                          pCurrCode = wCurrCode,
                          pType = 'B',
                          pLocation = wLocation,
                          pIsInternal = IsShowInternalTran ? 'Y' : 'N',
                          bPageNum = __UcPagerVM.PageNum,
                          bPageSize = __UcPagerVM.PageSize,
                          pIsSysTran = IsThisSysTran ? "Y" : "N"
                      });
                    if (__PopChipTranRp.msg == "OK") {
                        if (__PopChipTranRp.wRecordCount > 0) {
                            DataSet_Detail = new List<object>(__PopChipTranRp.wLst);
                            selectedDataSet = DataSet_Detail.FirstOrDefault();
                            __UcPagerVM.RecordCount = __PopChipTranRp.wLst.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                            VisIsSysTran = Visibility.Visible;
                            DetailRecordCount = __UcPagerVM.RecordCount;
                        } else {
                            DetailRecordCount = 0;
                            DataSet_Detail = new List<object>();
                            wChip_S_Cash = 0;
                            wChip_S_CashChip = 0;
                            wChip_S_Cheque = 0;
                            wChip_W_Comm = 0;
                            wChip_W_Remittance = 0;
                            wChip_W_Win = 0;
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + __PopChipTranRp.msg);
                    }
                    break;
                case "PopCS_CA_Chip_Discount":
                    __PopChipTranRp =
                      await __repository.GetAgentSummary_ChipTran_DtlAsync(new GetAgentSummary_ChipTran_DtlRt() {
                          pAgentCodeIn = wAgentCodeIn,
                          pCompNo = wCompNo == 0 ? (((PopupAgentSummaryListModel)ParamIn).pCompNo) : wCompNo,
                          pCageCodeIn = wCageCodeIn == "" ? (((PopupAgentSummaryListModel)ParamIn).pCageCodeIn) : wCageCodeIn,
                          pCurrCode = wCurrCode,
                          pType = 'D',
                          pLocation = wLocation,
                          pIsInternal = IsShowInternalTran ? 'Y' : 'N',
                          bPageNum = __UcPagerVM.PageNum,
                          bPageSize = __UcPagerVM.PageSize,
                          pIsSysTran = "Y"
                      });
                    if (__PopChipTranRp.msg == "OK") {
                        if (__PopChipTranRp.wRecordCount > 0) {
                            DataSet_Detail = new List<object>(__PopChipTranRp.wLst);

                            __UcPagerVM.RecordCount = __PopChipTranRp.wLst.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                            VisIsSysTran = Visibility.Visible;
                            DetailRecordCount = __UcPagerVM.RecordCount;
                        } else {
                            DetailRecordCount = 0;
                            DataSet_Detail = new List<object>();
       
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + __PopChipTranRp.msg);
                    }
                    break;
                case "PopCS_CA_HoldChipAmt":
                    __PopHoldChipRp =
                        await __repository.GetAgentSummary_CapitalTran_DtlAsync(new GetAgentSummary_CapitalTran_DtlRt() {
                            pAgentCodeIn = wAgentCodeIn,
                            pAgentCName = "",
                            pLineGrp = LoginInfo.wLineGrp,
                            pTranType = "",
                            pRefNo = "",
                            pLocationGrp = "",
                            pCompNo = wCompNo == 0 ? (((PopupAgentSummaryListModel)ParamIn).pCompNo) : wCompNo,
                            pCageCodeIn = wCageCodeIn == "" ? (((PopupAgentSummaryListModel)ParamIn).pCageCodeIn) : wCageCodeIn,
                            pCurrCode = wCurrCode,
                            pType = 'H',
                            pStatus = 'O',
                            pShowStoreOutstanding = 'N',
                            pDayIssueInterest = 0,
                            pLocation = wLocation,
                            pIsInternal = IsShowInternalTran ? 'Y' : 'N',
                            bPageNum = __UcPagerVM.PageNum,
                            bPageSize = __UcPagerVM.PageSize
                        });
                    if (__PopHoldChipRp.msg == "OK") {
                        if (__PopHoldChipRp.wRecordCount > 0) {
                            //CreatePopup_List(new PopupListModel() {
                            //    pView = _GridView,
                            //    pDataSet = new List<object>(_PopHoldChipRp.wLst),
                            //    pTitle = Lang.txtDetailInfo
                            //});
                            DataSet_Detail = new List<object>(__PopHoldChipRp.wLst);
                            __UcPagerVM.RecordCount = __PopHoldChipRp.wLst.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                            DetailRecordCount = __UcPagerVM.RecordCount;
                        } else {
                            DetailRecordCount = 0;
                            DataSet_Detail = new List<object>();
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + __PopHoldChipRp.msg);
                    }
                    break;
                case "PopCS_CA_IOUPenalty":
                    __PopIOUPenalty_ByMTypeRp =
                       await __repository.GetIOUPenalty_ByMTypeAsync(new GetIOUPenalty_ByMTypeRt() {
                           pAgentCodeIn = wAgentCodeIn,
                           pCompNo = wCompNo == 0 ? (((PopupAgentSummaryListModel)ParamIn).pCompNo) : wCompNo,
                           pCageCodeIn = wCageCodeIn == "" ? (((PopupAgentSummaryListModel)ParamIn).pCageCodeIn) : wCageCodeIn,
                           pCurrCode = wCurrCode,
                           pLocation = wLocation,
                           pIOURid = 0,
                           pOutStandOnly = "Y",
                           pMtype = wMType ?? "",
                           bPageNum = __UcPagerVM.PageNum,
                           bPageSize = __UcPagerVM.PageSize
                       });
                    if (__PopIOUPenalty_ByMTypeRp.msg == "OK") {
                        if (__PopIOUPenalty_ByMTypeRp.wLst.Count() > 0) {
                            DataSet_Detail = new List<object>(__PopIOUPenalty_ByMTypeRp.wLst);
                            VisShowInternalTran = Visibility.Collapsed;
                            __UcPagerVM.RecordCount = __PopIOUPenalty_ByMTypeRp.wLst.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                            DetailRecordCount = __UcPagerVM.RecordCount;
                        } else {
                            DetailRecordCount = 0;
                            DataSet_Detail = new List<object>();
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + __PopIOUPenalty_ByMTypeRp.msg);
                    }
                    break;

                case "PopCS_CA_Rolling":
                    _PopRollChkSumRp =
                        __repository.GetRollChkSum_ByCurrCode(new GetRollChkSum_ByCurrCodeRt() {
                            pAgentCodeIn = wAgentCodeIn,
                            pCurrCode = wCurrCode,
                            pYear = wYear,
                            pMonth = wMonth,
                            pLocation = wLocation,
                            pCompNo = wCompNo == 0 ? (((PopupAgentSummaryListModel)ParamIn).pCompNo) : wCompNo,
                            pCageCodeIn = wCageCodeIn == "" ? (((PopupAgentSummaryListModel)ParamIn).pCageCodeIn) : wCageCodeIn,
                            bPageNum = __UcPagerVM.PageNum,
                            bPageSize = __UcPagerVM.PageSize,
                            pWithHiddenPlay = WithHiddenPlay
                        });
                    if (_PopRollChkSumRp.msg == "OK") {
                        if (_PopRollChkSumRp.wRecordCount > 0) {
                            DataSet_Detail = new List<object>(_PopRollChkSumRp.wLst);
                            VisShowInternalTran = Visibility.Collapsed;
                            __UcPagerVM.RecordCount = _PopRollChkSumRp.wLst.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                            DetailRecordCount = __UcPagerVM.RecordCount;
                        } else {
                            DetailRecordCount = 0;
                            DataSet_Detail = new List<object>();
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _PopRollChkSumRp.msg);
                    }

                    break;

                case "PopCS_CA_Rolling_Instant":
                    _PopRollChkSum_InstantRp =
                        __repository.GetRollChkSum_ByCurrCode_Instant(new GetRollChkSum_ByCurrCode_InstantRt() {
                            pAgentCodeIn = wAgentCodeIn,
                            pCurrCode = wCurrCode,
                            pYear = wYear,
                            pMonth = wMonth,
                            pLocation = wLocation,
                            pCompNo = wCompNo == 0 ? (((PopupAgentSummaryListModel)ParamIn).pCompNo) : wCompNo,
                            pCageCodeIn = wCageCodeIn == "" ? (((PopupAgentSummaryListModel)ParamIn).pCageCodeIn) : wCageCodeIn,
                            bPageNum = __UcPagerVM.PageNum,
                            bPageSize = __UcPagerVM.PageSize
                        });
                    if (_PopRollChkSum_InstantRp.msg == "OK") {
                        if (_PopRollChkSum_InstantRp.wRecordCount > 0) {
                            DataSet_Detail = new List<object>(_PopRollChkSum_InstantRp.wLst);
                            VisShowInternalTran = Visibility.Collapsed;
                            __UcPagerVM.RecordCount = _PopRollChkSum_InstantRp.wLst.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                            DetailRecordCount = __UcPagerVM.RecordCount;
                        } else {
                            DetailRecordCount = 0;
                            DataSet_Detail = new List<object>();
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _PopRollChkSum_InstantRp.msg);
                    }

                    break;
                case "PopCS_CA_ChipTranI":
                    _PopChipTranRp =
                        __repository.GetChipTran(new GetChipTranRt() {
                            pAgentCodeIn = wAgentCodeIn,
                            pCompNo = wCompNo == 0 ? (((PopupAgentSummaryListModel)ParamIn).pCompNo) : wCompNo,
                            pCageCodeIn = wCageCodeIn == "" ? (((PopupAgentSummaryListModel)ParamIn).pCageCodeIn) : wCageCodeIn,
                            pCurrCode = wCurrCode,
                            pType = 'I',
                            pLocation = wLocation,
                            pIsInternal = "Y",
                            pIsIncForeignGrp = "Y",
                            pIsSysTran = "Y",//2019-03-31 Fix 有Case 存單在集團概況->存單 可以看到金額，但Poup出來時的右邊Details沒有(e.g.AA9477)，發現Record是wIsSysTran = 'Y'，所以加上這個Param
                            bPageNum = __UcPagerVM.PageNum,
                            bPageSize = __UcPagerVM.PageSize,
                            pIsShowBPlay_B = "A"
                        });
                    if (_PopChipTranRp.msg == "OK") {
                        if (_PopChipTranRp.wRecordCount > 0) {
                            DataSet_Detail = new List<object>(_PopChipTranRp.wLst);
                            VisShowInternalTran = Visibility.Collapsed;
                            __UcPagerVM.RecordCount = _PopChipTranRp.wLst.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                            DetailRecordCount = __UcPagerVM.RecordCount;
                        } else {
                            DetailRecordCount = 0;
                            DataSet_Detail = new List<object>();
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _PopChipTranRp.msg);
                    }
                    break;

                case "PopCS_CI_M_Amount":
                    _PopMthInterestByCompRp = __repository.GetCapitalTranDtl_ByComp(new GetCapitalTranDtl_ByCompRt() {
                        pAgentCodeIn = wAgentCodeIn,
                        pStatus = 'O',
                        pType = 'M',
                        pCompNo = wCompNo == 0 ? (((PopupAgentSummaryListModel)ParamIn).pCompNo) : wCompNo,
                        pCageCodeIn = wCageCodeIn == "" ? (((PopupAgentSummaryListModel)ParamIn).pCageCodeIn) : wCageCodeIn,
                        pCurrCode = wCurrCode,
                        pToCurrCode = wToCurrCode,
                        bPageNum = __UcPagerVM.PageNum,
                        bPageSize = __UcPagerVM.PageSize
                    });
                    if (_PopMthInterestByCompRp.msg == "OK") {
                        if (_PopMthInterestByCompRp.wRecordCount > 0) {
                            DataSet_Detail = new List<object>(_PopMthInterestByCompRp.wLst);
                            VisShowInternalTran = Visibility.Collapsed;
                            __UcPagerVM.RecordCount = _PopMthInterestByCompRp.wLst.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                            DetailRecordCount = __UcPagerVM.RecordCount;
                        } else {
                            DetailRecordCount = 0;
                            DataSet_Detail = new List<object>();
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _PopMthInterestByCompRp.msg);
                    }
                    break;
            }
            IsBusy = false;
        }

        private Visibility __VisSubHeader = Visibility.Collapsed;
        public Visibility VisSubHeader {
            get { return __VisSubHeader; }
            set { Set(() => VisSubHeader, ref __VisSubHeader, value); }
        }

        private Visibility _VisShowInternalTran = Visibility.Visible;

        public Visibility VisShowInternalTran { get { return _VisShowInternalTran; } set { Set(() => VisShowInternalTran, ref _VisShowInternalTran, value); } }

        private bool _IsShowInternalTran;

        public bool IsShowInternalTran {
            get { return _IsShowInternalTran; }
            set {
                Set(() => IsShowInternalTran, ref _IsShowInternalTran, value);
                LoadDetail();
            }
        }

        private Visibility _VisIsSysTran = Visibility.Visible;

        public Visibility VisIsSysTran { get { return _VisIsSysTran; } set { Set(() => VisIsSysTran, ref _VisIsSysTran, value); } }

        private bool _IsSysTran = true;

        public bool IsThisSysTran {
            get { return _IsSysTran; }
            set {
                Set(() => IsThisSysTran, ref _IsSysTran, value);
                LoadDetail();
            }
        }

        private UcPagerViewModel __UcPagerVM;

        public UcPagerViewModel UcPagerVM {
            get {
                if (__UcPagerVM == null) {
                    __UcPagerVM = new UcPagerViewModel();
                    __UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return __UcPagerVM;
            }
        }
        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    LoadDetail();
                    break;
            }
        }

        private string __pPageName;
        public string pPageName {
            get { return __pPageName; }
            set { Set(() => pPageName, ref __pPageName, value); }
        }

        private GridView __DisplayView;
        public GridView DisplayView { get { return __DisplayView; } set { Set(() => DisplayView, ref __DisplayView, value); } }

        private GridView __DisplayView_Detail;
        public GridView DisplayView_Detail { get { return __DisplayView_Detail; } set { Set(() => DisplayView_Detail, ref __DisplayView_Detail, value); } }

        private List<object> __DataSet;
        public List<object> DataSet { get { return __DataSet; } set { Set(() => DataSet, ref __DataSet, value); } }

        private List<object> __DataSet_Detail;
        public List<object> DataSet_Detail {
            get { return __DataSet_Detail; }
            set {
                Set(() => DataSet_Detail, ref __DataSet_Detail, value);
            }
        }

        private List<PopupList_Summary> __DataSet_Summary;
        public List<PopupList_Summary> DataSet_Summary { get { return __DataSet_Summary; } set { Set(() => DataSet_Summary, ref __DataSet_Summary, value); } }

        private string _Title;
        public string Title { get { return _Title; } set { Set(() => Title, ref _Title, value); } }

        private string __wAgentCodeIn;
        public string wAgentCodeIn {
            get { return __wAgentCodeIn; }
            set { Set(() => wAgentCodeIn, ref __wAgentCodeIn, value); }
        }

        private string __wYear;
        public string wYear {
            get { return __wYear; }
            set { Set(() => wYear, ref __wYear, value); }
        }

        private string __wMonth;
        public string wMonth {
            get { return __wMonth; }
            set { Set(() => wMonth, ref __wMonth, value); }
        }

        private string __wLocation;

        private string wLocation {
            get { return __wLocation; }
            set { Set(() => wLocation, ref __wLocation, value); }
        }

        private int __wCompNo;
        public int wCompNo {
            get { return __wCompNo; }
            set { Set(() => wCompNo, ref __wCompNo, value); }
        }

        private string __wCageCodeIn;

        public string wCageCodeIn {
            get { return __wCageCodeIn; }
            set { Set(() => wCageCodeIn, ref __wCageCodeIn, value); }
        }

        private string __wCurrCode;
        public string wCurrCode {
            get { return __wCurrCode; }
            set { Set(() => wCurrCode, ref __wCurrCode, value); }
        }

        private string __wToCurrCode;
        public string wToCurrCode {
            get { return __wToCurrCode; }
            set { Set(() => wToCurrCode, ref __wToCurrCode, value); }
        }

        private string __wMType;
        public string wMType {
            get { return __wMType; }
            set { Set(() => wMType, ref __wMType, value); }
        }

        private string __wChipCode;
        public string wChipCode {
            get { return __wChipCode; }
            set { Set(() => wChipCode, ref __wChipCode, value); }
        }
        private char __withHiddenPlay='N';
        public char WithHiddenPlay {
            get { return __withHiddenPlay; }
            set { Set(() => WithHiddenPlay, ref __withHiddenPlay, value); }
        }

        private Visibility __VisDepositType = Visibility.Collapsed;
        public Visibility VisDepositType {
            get { return __VisDepositType; }
            set { Set(() => VisDepositType, ref __VisDepositType, value); }
        }

        private decimal __wChip_S_Cash;
        public decimal wChip_S_Cash {
            get { return __wChip_S_Cash; }
            set { Set(() => wChip_S_Cash, ref __wChip_S_Cash, value); }
        }
        private decimal __wChip_S_CashChip;
        public decimal wChip_S_CashChip {
            get { return __wChip_S_CashChip; }
            set { Set(() => wChip_S_CashChip, ref __wChip_S_CashChip, value); }
        }
        private decimal __wChip_S_Cheque;
        public decimal wChip_S_Cheque {
            get { return __wChip_S_Cheque; }
            set { Set(() => wChip_S_Cheque, ref __wChip_S_Cheque, value); }
        }
        private decimal __wChip_W_Remittance;
        public decimal wChip_W_Remittance {
            get { return __wChip_W_Remittance; }
            set { Set(() => wChip_W_Remittance, ref __wChip_W_Remittance, value); }
        }
        private decimal __wChip_W_Comm;
        public decimal wChip_W_Comm {
            get { return __wChip_W_Comm; }
            set { Set(() => wChip_W_Comm, ref __wChip_W_Comm, value); }
        }
        private decimal __wChip_W_Win;
        public decimal wChip_W_Win {
            get { return __wChip_W_Win; }
            set { Set(() => wChip_W_Win, ref __wChip_W_Win, value); }
        }


        private int __RecordCount = 0;
        public int RecordCount { get { return __RecordCount; } set { Set(() => RecordCount, ref __RecordCount, value); } }

        private int __DetailRecordCount = 0;
        public int DetailRecordCount { get { return __DetailRecordCount; } set { Set(() => DetailRecordCount, ref __DetailRecordCount, value); } }

        private string Convert_10K(decimal? pvalue) {
            return ((decimal)__converter_10K.Convert(pvalue ?? 0, null, null, null)).ToString(Share.Global.Constants.ConstantString.STR_AMT_FORMAT);
        }

    }
}