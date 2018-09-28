using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.CreditControl.CreditControlService;
using RollsMary.CreditControl.Model;
using RollsMary.CreditControl.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper.Converters;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;

namespace RollsMary.CreditControl.ViewModel.Popup {

    public class PopupCreditControlListViewModel : ViewModelBase {
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__UcPagerVM != null) {
                __UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                __UcPagerVM.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupCreditControlListViewModel>(TypeKey);
        }

        private CreditControlRepository __repository = new CreditControlRepository();
        private Share.Helper.Converters.Amount10kConvertor __converter_10K = new Share.Helper.Converters.Amount10kConvertor();
        private GetCreditControl_CapitalTran_DtlRp __PopHoldChipRp = new GetCreditControl_CapitalTran_DtlRp();
        private GetCreditControl_ChipTran_DtlRp __PopChipTranRp = new GetCreditControl_ChipTran_DtlRp();
        private GetCapitalTranDtl_ByCompRp _PopMthInterestByCompRp = new GetCapitalTranDtl_ByCompRp();
        private GetCreditControl_FreezeDtlRp _PopCreditControl_FreezeDtlRp = new GetCreditControl_FreezeDtlRp();

        public PopupCreditControlListViewModel() {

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
                if (ParamIn is PopupCreditControlListModel) {
                    DisplayView = ((PopupCreditControlListModel)ParamIn).pView;
                    DataSet = ((PopupCreditControlListModel)ParamIn).pDataSet;
                    ModuleTitle = ((PopupCreditControlListModel)ParamIn).pTitle;
                    TitleName = ((PopupCreditControlListModel)ParamIn).pTitle;
                    Title = ((PopupCreditControlListModel)ParamIn).pTitle;
                    pPageName = ((PopupCreditControlListModel)ParamIn).pPage;
                    wAgentCodeIn = ((PopupCreditControlListModel)ParamIn).pAgentCodeIn;
                    wCurrCode = ((PopupCreditControlListModel)ParamIn).pCurrCode;
                    wToCurrCode = ((PopupCreditControlListModel)ParamIn).pCurrCode;
                    wLocation = ((PopupCreditControlListModel)ParamIn).pLocation;
                    wIsFreezed = ((PopupCreditControlListModel)ParamIn).pIsFreezed;
                    wShowSubsidiary = ((PopupCreditControlListModel)ParamIn).pShowSubsidiary;
                    RecordCount = DataSet.Count;
                } else if ((ParamIn.GetType()).Name == "PopupCreditControlListModel") {
                    PopupCreditControlListModel _result = Share.Utils.CastWithPropertyNames<PopupCreditControlListModel>(ParamIn);
                    DisplayView = _result.pView;
                    DataSet = _result.pDataSet;
                    ModuleTitle = _result.pTitle;
                    TitleName = _result.pTitle;
                    Title = _result.pTitle;
                    pPageName = _result.pPage;
                    wAgentCodeIn = _result.pAgentCodeIn;
                    wCurrCode = _result.pCurrCode;
                    wToCurrCode = _result.pCurrCode;
                    wLocation = _result.pLocation;
                    wIsFreezed = _result.pIsFreezed;
                    wShowSubsidiary = _result.pShowSubsidiary;
                    RecordCount = DataSet.Count;
                }
            }

            if (pPageName == "Pop_FreezeDtl") {
                HdrName = Lang.global_txtIOUFreeze;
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
            GridViewColumn _Col_wStoreType = new GridViewColumn { Header = Lang.txtBChipStoreType, DisplayMemberBinding = new Binding("wStoreType") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.ChipStoreTypeLst.Options_ALL } };
            GridViewColumn _Col_wCashChip = new GridViewColumn { Header = Lang.wCashChip_Tenk, DisplayMemberBinding = new Binding("wCashChip") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wGrpTotAmt_Cash = new GridViewColumn { Header = Lang.wCashChip_ToNew_Tenk, DisplayMemberBinding = new Binding("wGrpTotAmt_Cash") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wRemark = new GridViewColumn { Header = Lang.wRemark, CellTemplate = Application.Current.FindResource("Template_Remark") as DataTemplate };
            GridViewColumn _Col_wDate = new GridViewColumn { Header = Lang.global_txtInputDate, DisplayMemberBinding = new Binding("wDate") { StringFormat = ConstantString.STR_DATE } };
            GridViewColumn _Col_wUpdByCName = new GridViewColumn { Header = Lang.wUpdBy, DisplayMemberBinding = new Binding("wUpdByCName") };
            GridViewColumn _Col_wTotSetAmt_Cash = new GridViewColumn { Header = Lang.wCageBalance, DisplayMemberBinding = new Binding("wTotSetAmt_Cash") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wCageCName = new GridViewColumn { Header = Lang.wComp, DisplayMemberBinding = new Binding("wCageCName") };

            GridViewColumn _Col_wAgentCode = new GridViewColumn { Header = Lang.global_txtAgent, CellTemplate = Application.Current.FindResource("Template_AgentCode") as DataTemplate };
            GridViewColumn _Col_wAgentCName = new GridViewColumn { Header = Lang.global_txtCName, DisplayMemberBinding = new Binding("wAgentCName") };
            GridViewColumn _Col_wRefNo_Text = new GridViewColumn { Header = Lang.wRefNo, DisplayMemberBinding = new Binding("wRefNo") };
            GridViewColumn _Col_wAmount_CashChip = new GridViewColumn { Header = Lang.wCashChip_Tenk, DisplayMemberBinding = new Binding("wAmount") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };

            GridViewColumn _Col_wRefNo = new GridViewColumn { Header = Lang.wRefNo, CellTemplate = Application.Current.FindResource("Template_IOURefNo") as DataTemplate };
            GridViewColumn _Col_wOutstandAmt = new GridViewColumn { Header = Lang.wPendingAmount, DisplayMemberBinding = new Binding("wOutstandAmt") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wOutstandAmtHKD = new GridViewColumn { Header = Lang.wOutstandAmountHKD, DisplayMemberBinding = new Binding("wOutstandAmtHKD") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };

            GridViewColumn _Col_wDayIssueInterest = new GridViewColumn { Header = Lang.txtIssueInterestDate, DisplayMemberBinding = new Binding("wDayIssueInterest") };
            GridViewColumn _Col_wMthInterestAmt = new GridViewColumn { Header = Lang.wMthInterestAmt, DisplayMemberBinding = new Binding("wAmount") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wUpdDt = new GridViewColumn { Header = Lang.wUpdDt, DisplayMemberBinding = new Binding("wUpdDt") { StringFormat = ConstantString.STR_DATETIME } };
            GridViewColumn _Col_wSysRemark = new GridViewColumn { Header = Lang.wInternalRemark, CellTemplate = Application.Current.FindResource("Template_SysRemark") as DataTemplate };

            GridViewColumn _Col_wIOURefNo = new GridViewColumn { Header = Lang.txtIOURefNo, CellTemplate = Application.Current.FindResource("Template_IOURefNo") as DataTemplate };
            GridViewColumn _Col_wFreezeAmt = new GridViewColumn { Header = Lang.wFreezeAmt, DisplayMemberBinding = new Binding("wFreezeAmt") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wStartDate = new GridViewColumn { Header = Lang.global_txtInputDate, DisplayMemberBinding = new Binding("wStartDate") { StringFormat = ConstantString.STR_DATE } };


            DisplayView_Detail = new GridView();
            switch (pPageName) {
                case "PopCS_Amount":
                    //DisplayView_Detail.Columns.Add(_Col_wCompCName);
                    DisplayView_Detail.Columns.Add(_Col_wCageCName);
                    DisplayView_Detail.Columns.Add(_Col_wCurDateTime);
                    DisplayView_Detail.Columns.Add(_Col_wDepositor);
                    DisplayView_Detail.Columns.Add(_Col_wTranType_Chip);
                    DisplayView_Detail.Columns.Add(_Col_wStoreType);
                    DisplayView_Detail.Columns.Add(_Col_wCurrCode);
                    DisplayView_Detail.Columns.Add(_Col_wCashChip);
                    if (wCompNo != 0)
                        DisplayView_Detail.Columns.Add(_Col_wTotSetAmt_Cash);
                    if (!string.IsNullOrEmpty(wCurrCode))
                        DisplayView_Detail.Columns.Add(_Col_wGrpTotAmt_Cash);
                    DisplayView_Detail.Columns.Add(_Col_wRemark);
                    DisplayView_Detail.Columns.Add(_Col_wDate);
                    DisplayView_Detail.Columns.Add(_Col_wUpdByCName);
                    break;
                case "PopHoldChip_Amount":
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
                    DisplayView_Detail.Columns.Add(_Col_wDate);
                    DisplayView_Detail.Columns.Add(_Col_wUpdByCName);
                    break;
                case "PopCS_CA_IOUPenalty":
                    DisplayView_Detail.Columns.Add(_Col_wCompCName);
                    DisplayView_Detail.Columns.Add(_Col_wRefNo);
                    DisplayView_Detail.Columns.Add(_Col_wCurrCode);
                    DisplayView_Detail.Columns.Add(_Col_wOutstandAmt);
                    DisplayView_Detail.Columns.Add(_Col_wOutstandAmtHKD);
                    break;
                case "PopCS_CI_M_Amount":
                    //DisplayView_Detail.Columns.Add(_Col_wCompCName);
                    DisplayView_Detail.Columns.Add(_Col_wCageCName);
                    DisplayView_Detail.Columns.Add(_Col_wAgentCode);
                    DisplayView_Detail.Columns.Add(_Col_wRefNo_Text);
                    DisplayView_Detail.Columns.Add(_Col_wAgentCName);
                    DisplayView_Detail.Columns.Add(_Col_wDayIssueInterest);
                    DisplayView_Detail.Columns.Add(_Col_wCurrCode);
                    DisplayView_Detail.Columns.Add(_Col_wMthInterestAmt);
                    DisplayView_Detail.Columns.Add(_Col_wRemark);
                    DisplayView_Detail.Columns.Add(_Col_wSysRemark);
                    DisplayView_Detail.Columns.Add(_Col_wUpdDt);
                    DisplayView_Detail.Columns.Add(_Col_wUpdByCName);
                    break;
                case "Pop_FreezeDtl":
                    DisplayView_Detail.Columns.Add(_Col_wIOURefNo);
                    DisplayView_Detail.Columns.Add(_Col_wFreezeAmt);
                    DisplayView_Detail.Columns.Add(_Col_wCurrCode);
                    DisplayView_Detail.Columns.Add(_Col_wStartDate);
                    DisplayView_Detail.Columns.Add(_Col_wAgentCode);
                    DisplayView_Detail.Columns.Add(_Col_wAgentCName);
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
                        case "PopCS_Amount":
                            if ((selectedDataSet is GetCreditControl_BAmountByCurrCodeResult)) {
                                wCompNo = (int)((GetCreditControl_BAmountByCurrCodeResult)selectedDataSet).wCompNo;
                                wCageCodeIn = ((GetCreditControl_BAmountByCurrCodeResult)selectedDataSet).wCageCodeIn;
                                wCurrCode = ((GetCreditControl_BAmountByCurrCodeResult)selectedDataSet).wCurrCode;
                                InitDetailCol();
                                __UcPagerVM.PageNum = 1;
                                //LoadDetail();
                            } else if (selectedDataSet.GetType().Name == "GetCreditControl_BAmountByCurrCodeResult") {
                                GetCreditControl_BAmountByCurrCodeResult _result = Share.Utils.CastWithPropertyNames<GetCreditControl_BAmountByCurrCodeResult>(selectedDataSet);
                                wCompNo = (int)_result.wCompNo;
                                wCageCodeIn = _result.wCageCodeIn;
                                wCurrCode = _result.wCurrCode;
                                InitDetailCol();
                                __UcPagerVM.PageNum = 1;
                                //LoadDetail();
                            }
                            break;
                        case "PopHoldChip_Amount":
                            if ((selectedDataSet is GetCreditControl_HoldChipAmtByCurrCodeResult)) {
                                wCompNo = (int)((GetCreditControl_HoldChipAmtByCurrCodeResult)selectedDataSet).wCompNo;
                                wCurrCode = ((GetCreditControl_HoldChipAmtByCurrCodeResult)selectedDataSet).wCurrCode;
                                wCageCodeIn = ((GetCreditControl_HoldChipAmtByCurrCodeResult)selectedDataSet).wCageCodeIn;
                                InitDetailCol();
                                __UcPagerVM.PageNum = 1;
                                //LoadDetail();
                            } else if (selectedDataSet.GetType().Name == "GetCreditControl_HoldChipAmtByCurrCode") {
                                GetCreditControl_HoldChipAmtByCurrCodeResult _result = Share.Utils.CastWithPropertyNames<GetCreditControl_HoldChipAmtByCurrCodeResult>(selectedDataSet);
                                wCompNo = (int)_result.wCompNo;
                                wCurrCode = _result.wCurrCode;
                                InitDetailCol();
                                __UcPagerVM.PageNum = 1;
                                //LoadDetail();
                            }
                            break;
                        case "PopCS_CI_M_Amount":
                            //wCompNo = (int)((GetCreditControl_MthInterestByCompResult)selectedDataSet).wCompNo;
                            //wCurrCode = ((GetCreditControl_MthInterestByCompResult)selectedDataSet).wCurrCode;
                            //wCageCodeIn = ((GetCreditControl_MthInterestByCompResult)selectedDataSet).wCageCodeIn;
                            wCompNo = (int)((GetAgentSummary_MthInterestByCompResult)selectedDataSet).wCompNo;
                            wCurrCode = ((GetAgentSummary_MthInterestByCompResult)selectedDataSet).wCurrCode;
                            wCageCodeIn = ((GetAgentSummary_MthInterestByCompResult)selectedDataSet).wCageCodeIn;
                            InitDetailCol();
                            __UcPagerVM.PageNum = 1;
                            break;
                        case "Pop_FreezeDtl":
                            wIOUAgentCodeIn = ((GetCreditControl_FreezeV2Result)selectedDataSet).wIOUAgentCodeIn;
                            wCurrCode = ((GetCreditControl_FreezeV2Result)selectedDataSet).wCurrCode;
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
                case "PopCS_Amount":
                    __PopChipTranRp =
                      await __repository.GetCreditControl_ChipTran_DtlAsync(new GetCreditControl_ChipTran_DtlRt() {
                          pAgentCodeIn = wAgentCodeIn,
                          pCompNo = wCompNo,
                          pCageCode = wCageCodeIn,
                          pCurrCode = wCurrCode,
                          pType = 'B',
                          pLocation = wLocation,
                          pIsInternal = IsShowInternalTran ? 'Y' : 'N',
                          bPageNum = __UcPagerVM.PageNum,
                          bPageSize = __UcPagerVM.PageSize
                      });
                    if (__PopChipTranRp.msg == "OK") {
                        if (__PopChipTranRp.wRecordCount > 0) {
                            DataSet_Detail = new List<object>(__PopChipTranRp.wLst);
                            __UcPagerVM.RecordCount = __PopChipTranRp.wLst.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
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
                case "PopHoldChip_Amount":
                    __PopHoldChipRp =
                        await __repository.GetCreditControl_CapitalTran_DtlAsync(new GetCreditControl_CapitalTran_DtlRt() {
                            pAgentCodeIn = wAgentCodeIn,
                            pAgentCName = "",
                            pLineGrp = LoginInfo.wLineGrp,
                            pTranType = "",
                            pRefNo = "",
                            pLocationGrp = "",
                            pCompNo = wCompNo,
                            pCageCodeIn = wCageCodeIn,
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
                case "PopCS_CI_M_Amount":
                    _PopMthInterestByCompRp = __repository.GetCapitalTranDtl_ByComp(new GetCapitalTranDtl_ByCompRt() {
                        pAgentCodeIn = wAgentCodeIn,
                        pStatus = 'O',
                        pType = 'M',
                        pCompNo = wCompNo,
                        pCageCodeIn = wCageCodeIn,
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
                case "Pop_FreezeDtl":
                    _PopCreditControl_FreezeDtlRp = __repository.GetCreditControl_FreezeDtl(new GetCreditControl_FreezeDtlRt() {
                        pAgentCodeIn = wAgentCodeIn,
                        pIOUAgentCodeIn = wIOUAgentCodeIn,
                        pCurrCode = wCurrCode,
                        pIsFreezed = wIsFreezed,
                        pShowSubsidiary = wShowSubsidiary,
                        bPageNum = __UcPagerVM.PageNum,
                        bPageSize = __UcPagerVM.PageSize
                    });
                    if (_PopCreditControl_FreezeDtlRp.msg == "OK") {
                        if (_PopCreditControl_FreezeDtlRp.wRecordCount > 0) {
                            DataSet_Detail = new List<object>(_PopCreditControl_FreezeDtlRp.wLst);
                            VisShowInternalTran = Visibility.Collapsed;
                            __UcPagerVM.RecordCount = _PopCreditControl_FreezeDtlRp.wLst.Select(s => s.wCnt).FirstOrDefault() ?? 0;
                            DetailRecordCount = __UcPagerVM.RecordCount;
                        } else {
                            DetailRecordCount = 0;
                            DataSet_Detail = new List<object>();
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _PopCreditControl_FreezeDtlRp.msg);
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

        private string __wIOUAgentCodeIn;
        public string wIOUAgentCodeIn {
            get { return __wIOUAgentCodeIn; }
            set { Set(() => wIOUAgentCodeIn, ref __wIOUAgentCodeIn, value); }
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

        private char __wIsFreezed = 'N';
        public char wIsFreezed {
            get { return __wIsFreezed; }
            set { Set(() => wIsFreezed, ref __wIsFreezed, value); }
        }

        private char __wShowSubsidiary = 'N';
        public char wShowSubsidiary {
            get { return __wShowSubsidiary; }
            set { Set(() => wShowSubsidiary, ref __wShowSubsidiary, value); }
        }

        private string __HdrName = Lang.global_txtAmountByCage;
        public string HdrName {
            get { return __HdrName; }
            set { Set(() => HdrName, ref __HdrName, value); }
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