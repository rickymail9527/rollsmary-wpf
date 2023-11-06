
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Enquiry.EnquiryService;
using RollsMary.Enquiry.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

namespace RollsMary.Enquiry.ViewModel {
    public class RollingEnquiryViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            //if (_UcPagerVM != null) {
            //    _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
            //    _UcPagerVM.Cleanup();
            //}
            __spvm.Cleanup();
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RollingEnquiryViewModel>(TypeKey);
        }

        //private EnquiryRepository _repository = new EnquiryRepository();
        private IEnquiryRepository _repository;
        private string _showLevel = string.Empty;
               
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.ROLLINGENQUIRY;
            ModuleTitle = "Rolling Tran Lst";

            base.TitleName = Lang.typeCOUNTERROLLING_Core;
            base.Set_ViewModel();
        }


        private bool _IsHiddenMask = false;

        public bool IsHiddenMask {
            get { return _IsHiddenMask; }
            set { Set(() => IsHiddenMask, ref _IsHiddenMask, value); }
        }

       

        private AuthorizedModel __Authorized = null;
        public RollingEnquiryViewModel(IEnquiryRepository pRepository) {
            _repository = pRepository;
            ShowNameColumnCommand = new RelayCommand(OnShowNameColumnCommand);
        }



        public override void Preload() {
            //LoadData();
            __spvm.wText1 = "0";
            string _enableSettleCurrCode = SysInfo.mSysTable.Where(x => x.wItemCode == "IS_NOT_ENABLE_RATE_TYPE_LOCATION" && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault() ?? "N";
            string[] _enableSettleCurrCodeList = string.IsNullOrEmpty(_enableSettleCurrCode) ? new string[] { } : _enableSettleCurrCode.Split(',');
            IsShowSettleCurrCode = !_enableSettleCurrCodeList.Any(x => x == LoginInfo.wLocation.ToString());
            base.Preload();
        }

        public override void Run_SavePrintCommand() {
            base.Run_SavePrintCommand();
        }

        private ObservableCollection<GetRollEnqResult> _RollEnqData;
        private ObservableCollection<GetRollEnq_GrpResult> _RollEnqGrpData;
        public ObservableCollection<GetRollEnqResult> RollEnqData {
            get { return _RollEnqData; }
            set { Set(() => RollEnqData, ref _RollEnqData, value); }
        }

        public ObservableCollection<GetRollEnq_GrpResult> RollEnqGrpData {
            get { return _RollEnqGrpData; }
            set { Set(() => RollEnqGrpData, ref _RollEnqGrpData, value); }
        }

        private ObservableCollection<GetRollEnqResult> _RollEnqDtlData;
        public ObservableCollection<GetRollEnqResult> RollEnqDtlData {
            get { return _RollEnqDtlData; }
            set { Set(() => RollEnqDtlData, ref _RollEnqDtlData, value); }
        }

        private ObservableCollection<GetRollEnq_GrpResult> _RollEnqGrpDtlData;
        public ObservableCollection<GetRollEnq_GrpResult> RollEnqGrpDtlData {
            get { return _RollEnqGrpDtlData; }
            set { Set(() => RollEnqGrpDtlData, ref _RollEnqGrpDtlData, value); }
        }

        private ObservableCollection<object> _DisplayHdrData;
        public ObservableCollection<object> DisplayHdrData {
            get { return _DisplayHdrData; }
            set { Set(() => DisplayHdrData, ref _DisplayHdrData, value); }
        }

        private ObservableCollection<object> _DisplayDtlData;
        public ObservableCollection<object> DisplayDtlData {
            get { return _DisplayDtlData; }
            set { Set(() => DisplayDtlData, ref _DisplayDtlData, value); }
        }

        public RelayCommand ShowNameColumnCommand { get; private set; }


        private bool __VisNameColumn = false;
        public bool VisNameColumn {
            get { return __VisNameColumn; }
            set { Set(() => VisNameColumn, ref __VisNameColumn, value); }
        }

        //Search Panel Binding
        private SearchPanelViewModel __spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__spvm == null) {
                    __spvm = new SearchPanelViewModel(this.FunctionCd);
                    __spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    IsHiddenMask = Check_RoleFunction("SHOWHIDDENPLAY", FunctionCd);
                    base.Set_ViewModel();

                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pSeq = 1,
                        pVisibility = true,
                        pControl = SearchControl.AgentCode,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.Company
                        ,
                        pSeq = 2,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pCompIsShowDropDownComp = false,
                        pCompIsShowAllLocation = true,
                        pCompIsShowCurrCode = true,
                        pCompIsShowChipCode = true,
                        pIsShowChipType = true,
                        pIsShowDoubleIdentity = true,
                        pIsShowPlayType = true
                    });
                    __spvm.UcCompanyVM.PropertyChanged += UcCompanyVM_PropertyChanged;
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList3,
                        pSeq = 3,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ItemList = GetSettleCurLst(__spvm.UcCompanyVM.wCurrCode),
                        pUcList_ItemListName = Lang.txtSettleCurrCode,
                        pUcList_ShowType = UcListShowType.ComboBox
                    });
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.DateTimePeriod,
                        pSeq = 4,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pDatePeriod_IsShowDateShift = false,
                        pDatePeriod_IsShowTime = false
                    });
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.Date,
                        pSeq = 5,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pDateIsShowDate = false,
                        pDateIsShowYearMth = true
                    });
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList1,
                        pSeq = 6,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ItemList = Share.Global.OptionLst.LeveSetOptLst.OptionsAll,
                        pUcList_ItemListName = Lang.global_txtLevel
                    });

                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.Text1,
                        pSeq = 7,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pText_Text = Lang.txtRollingMoney
                    });
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.CheckBox1,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pSeq = 8,
                        pCheckBox_Text = Lang.txtpRtnCur
                    });

                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.CheckBox2,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pSeq = 9,
                        pCheckBox_Text = Lang.wIncludeRollingAmount_Instant
                    });

                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.CheckBox6,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pSeq = 10,
                        pCheckBox_Text = Lang.txtLineGrpType

                    });

                    //2019-04-10 轉碼查詢 加上一個CHECKBOX 叫 "不包括柴戶口轉碼" Y : 不包括柴戶口,  N:包括柴戶口
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.CheckBox11,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pSeq = 11,
                        pCheckBox_Text = Lang.txt_ExcludePropsChipAcct
                    });

                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.CheckBox16,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pSeq = 12,
                        pCheckBox_Text = Lang.txtGLAcc

                    });

                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.CheckBox21,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pSeq = 13,
                        pCheckBox_Text = Lang.txtNormalRolling,

                    });

                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.CheckBox22,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pSeq = 14,
                        pCheckBox_Text = Lang.txtWithProgramRolling

                    });

                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.CheckBox23,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pSeq = 15,
                        pCheckBox_Text = Lang.txtWithSettleTranInstant

                    });

                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.CheckBox24,
                        pVisibility = IsHiddenMask,
                        pParentPanel = ParentPanel.NormalPanel,
                        pSeq = 16,
                        pCheckBox_Text = Lang.txtWithHiddenPlay

                    });

                    __spvm.UcAgentCodeVM.IsShowAgentRemark = false;
                    __spvm.UcAgentCodeVM.VisCompRelate = Visibility.Visible;
                    SetInitSearchPanel();
                }
                return __spvm;
            }
        }

        private void W_SelectionChanged(object sender, System.EventArgs e) {
            throw new System.NotImplementedException();
        }

        private void UcCompanyVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            //if (e.PropertyName == "wCompNo") {
            //    __spvm.UcList3VM.ItemList = __spvm.UcCompanyVM.CurrCodeResult;
            //}

            if (e.PropertyName == "wCurrCode" || e.PropertyName == "MutilComp") {
                __spvm.UcList3VM.ItemList = GetSettleCurLst(__spvm.UcCompanyVM.wCurrCode);
            }
        }

        private List<Share.Models.Option> GetSettleCurLst(string sCurrCode) {
            List<Share.Models.CurrencyModel> _rtn;
            _rtn = SysInfo.CurrencyList_All.Where(q => q.wCurrCode == sCurrCode).ToList();
            var compLst = __spvm.UcCompanyVM.MutilComp.SelectedItems.Select(q => q.wCompNo).ToList();
            if (SysInfo.RollComboAll != null) {
                var rollComboLst = new List<Share.Models.mRollComboModel>(); ;
                foreach (var rollCombo in SysInfo.RollComboAll.Where(w => compLst.Contains(w.wCompNo))) {
                    if (rollCombo.wCompNoAvailable == "") {
                        foreach (var compNo in compLst) {
                            if (rollCombo.wCompNo == compNo) {
                                rollComboLst.Add(rollCombo);
                                break;
                            }
                        }
                        continue;
                    } else {
                        foreach (var compNo in compLst) {
                            // if (rollCombo.wCompNo == compNo) {
                            if (rollCombo.wCompNoAvailable.Contains(compNo.ToString())) {
                                rollComboLst.Add(rollCombo);
                                break;
                            }
                            //}

                        }
                    }
                }

                string[] wSettleCurrCode = (rollComboLst.Where(q => q.wCurrCode == sCurrCode).Select(s => s.wSettleCurrCode).FirstOrDefault() ?? "").Split(',');
                _rtn = _rtn.Where(x => wSettleCurrCode.Contains(x.wToCurrCode) && x.wToCurrCode != sCurrCode).ToList();
            }

            if (!(SysInfo.mSysTable.Where(x => x.wItemCode == "IS_ENABLE_MARKER_SOURCE_CURRCODE" && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault() == "Y")) {
                _rtn = _rtn.Where(x => x.wToCurrCode == "HKD").ToList();
            }

            var retLst = _rtn.Select(s => new Share.Models.Option() { Key = s.wToCurrCode, Title = s.wToCName }).ToList();
            retLst.Insert(0, new Share.Models.Option { Key = "", Title = Lang.txtAll });

            return retLst;
        }

        private bool _IsDtlBusy;
        public bool IsDtlBusy { get { return _IsDtlBusy; } set { Set(() => IsDtlBusy, ref _IsDtlBusy, value); } }

        private bool _IsShowSettleCurrCode;
        public bool IsShowSettleCurrCode { get { return _IsShowSettleCurrCode; } set { Set(() => IsShowSettleCurrCode, ref _IsShowSettleCurrCode, value); } }

        //Command Function
        //Just override the command which you use.
        public override void Run_ResetCommand() {
            __spvm.Reset();
            __spvm.wText1 = "0";
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }
        public override bool Before_SearchCommand() {
            SearchStr = __spvm.GetSearchStr();
            __PageAgentCodeIn = __spvm.UcAgentCodeVM.wAgentCodeIn;

            return base.Before_SearchCommand();
        }
        public override void Run_SearchCommand() {
            //_UcPagerVM.PageNum = 1;
            //_UcDtlPagerVM.PageNum = 1;
            LoadData();
            base.Run_SearchCommand();
        }

        public override void Run_ListViewExportCommand(object pListView) {
            string _name = Func.GetListViewName(pListView);
            switch (_name) {
                case "DisplayHdrData":
                    if (_showLevel == "0")
                        base.Base_ListViewExport<GetRollEnqResult>(pListView, RollEnqData);
                    else
                        base.Base_ListViewExport<GetRollEnq_GrpResult>(pListView, RollEnqGrpData);
                    break;
                case "DisplayDtlData":
                    if (_showLevel == "0") {
                        if (((GetRollEnqResult)selectedRollEnq) != null) {
                            List<GetRollEnqResult> _pData = RollEnqDtlData.Where(q => q.wAgentCodeIn == ((GetRollEnqResult)selectedRollEnq).wAgentCodeIn && q.wCurCode == ((GetRollEnqResult)selectedRollEnq).wCurCode).OrderBy(q => q.wDate).ToList();
                            base.Base_ListViewExport<GetRollEnqResult>(pListView, _pData);
                        } else {
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        if (((GetRollEnq_GrpResult)selectedRollEnq) != null) {
                            List<GetRollEnq_GrpResult> _pData = RollEnqGrpDtlData.Where(q => q.wAgentCodeIn == ((GetRollEnq_GrpResult)selectedRollEnq).wAgentCodeIn && q.wCurCode == ((GetRollEnq_GrpResult)selectedRollEnq).wCurCode).OrderBy(q => q.wDnAgentCode).ToList();
                            base.Base_ListViewExport<GetRollEnq_GrpResult>(pListView, _pData);
                        } else {
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    }
                    break;

            }
        }

        #region Function


    private void LoadData() {
            GetRollEnqRt _rt = new GetRollEnqRt();
            decimal _rollingAmt = decimal.Zero;
            decimal.TryParse(__spvm.wText1, out _rollingAmt);

            _showLevel = __spvm.UcList1VM.SelectedItem.Key.Trim();
            _rt = new GetRollEnqRt() {
                pAgentCodeIn = __spvm.UcAgentCodeVM.wAgentCodeIn ?? "",
                pAgentCodeIn_CompRelate = __spvm.UcAgentCodeVM.wAgentCodeIn ?? "",
                pCompNoLst = string.Join(",", __spvm.UcCompanyVM.MutilComp.SelectedItems.Select(q => q.wCompNo).ToArray<int>()),
                pCageLst = string.Join(",", __spvm.UcCompanyVM.MutilComp.SelectedItems.Select(q => q.wCageCodeIn).ToArray<string>()),
                pChipType = __spvm.UcCompanyVM.wChipType ?? "",
                pFromDate = __spvm.UcDateTimePeriodVM.wFmDate,
                pToDate = __spvm.UcDateTimePeriodVM.wToDate,
                pLocationGrp = "",//__spvm.UcCompanyVM.wLocation,
                pRollingAmt = _rollingAmt * 10000,
                pRtnCur = __spvm.wCheckBox1 == "Y" ? "HKD" : "",
                pChipCode = __spvm.UcCompanyVM.wChipCode ?? "",
                pCurrCode = __spvm.UcCompanyVM.wCurrCode ?? "",
                pCustType = __spvm.UcCompanyVM.wDoubleIdentity ?? "",
                pPlayType = __spvm.UcCompanyVM.wPlayType ?? "",
                pShowLevel = _showLevel,//__spvm.UcList1VM.SelectedItem.Key,
                pYearMth = __spvm.UcDateVM.wYearMth,
                pLineGrp = LoginInfo.wLineGrp,
                pIncludeRollingInstant = __spvm.wCheckBox2,
                pSettleCurrCode = __spvm.UcList3VM.SelectedItem.Key,
                pIncludeLineGrpType = __spvm.wCheckBox6,
                pExcludePropsChipAcct = __spvm.wCheckBox11,
                pIncludeDownAgent = __spvm.wCheckBox16,
                pIsNormalEnq = __spvm.wCheckBox21,
                pIncludeProgramRolling = __spvm.wCheckBox22,
                pIncludeIsCheckOutSettle = __spvm.wCheckBox23,
                pWithHiddenPlay = __spvm.wCheckBox24

            };
            TotRollingTxt = Lang.global_txtTotalAmount + " : " + Lang.wRolling_10K;
            TotRollingSettleTxt = Lang.txtSettleCurrCode + " : ";
            TotRollingCount = Lang.txtTtlCount + " : ";

            if (DisplayHdrData != null)
                DisplayHdrData.Clear();
            if (DisplayDtlData != null)
                DisplayDtlData.Clear();

            if (_showLevel != "0" || __spvm.UcAgentCodeVM.wIsCompRelate)
                LoadRollEnqGrpData(_rt);
            else
                LoadRollEnqData(_rt);
        }


        private async void LoadRollEnqData(GetRollEnqRt _rt) {
            IsBusy = true;
            try {
                GetRollEnqRp _u = await _repository.GetRollEnq(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        RollEnqData = new ObservableCollection<GetRollEnqResult>(_u.wLst.Where(q => q.wRecType == "H"));
                        DisplayHdrData = new ObservableCollection<object>(RollEnqData);
                        //_UcPagerVM.RecordCount = RollEnqData.Where(q => q.wRecType == "H").Count();

                        RollEnqDtlData = new ObservableCollection<GetRollEnqResult>(_u.wLst.Where(q => q.wRecType == "D"));
                        //DisplayDtlData = new List<object>(RollEnqDtlData);
                        //_UcDtlPagerVM.RecordCount = RollEnqDtlData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        __isGrpData = false;
                        //Share.Helper.Converters.Amount10kConvertor _convert = new Amount10kConvertor();
                        foreach (GetRollEnqResult _curr in _u.wLst.GroupBy(p => new { p.wCurCode }).Select(g => g.First()).ToList()) {
                            TotRollingTxt += (Func.GetValueByBase(_u.wLst.Where(q => q.wRecType == "H" && q.wCurCode == _curr.wCurCode).Sum(q => q.wTotRollAmt).Value)).ToString(ConstantString.STR_AMT_FORMAT) + " " + _curr.wCurCode + " ";
                        }
                        foreach (GetRollEnqResult _curr in _u.wLst.GroupBy(p => new { p.wSettleCurrCode }).Select(g => g.First()).ToList()) {
                            TotRollingSettleTxt += _curr.wSettleCurrCode + " " + (Func.GetValueByBase(_u.wLst.Where(q => q.wRecType == "H" && q.wSettleCurrCode == _curr.wSettleCurrCode).Sum(q => q.wTotRollAmt).Value)).ToString(ConstantString.STR_AMT_FORMAT) + "    ";
                        }
                        TotRollingCount += _u.wLst.Where(q => q.wRecType == "H").Count().ToString();
                        HideColNum = IsShowSettleCurrCode ? "0,1" : "0,1,4";
                        HideHdrCols = IsShowSettleCurrCode ? "" : "3";
                        if (__spvm != null) {
                            __spvm.ShowShortSearchPanel();
                        }
                    } else {
                        //_UcPagerVM.RecordCount = 0;
                        if (RollEnqData != null)
                            RollEnqData.Clear();
                        if (RollEnqGrpData != null)
                            RollEnqGrpData.Clear();
                        if (DisplayHdrData != null)
                            DisplayHdrData.Clear();
                        if (DisplayDtlData != null)
                            DisplayDtlData.Clear();

                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }

                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                    if (RollEnqData != null)
                        RollEnqData.Clear();
                    if (RollEnqGrpData != null)
                        RollEnqGrpData.Clear();
                    if (DisplayHdrData != null)
                        DisplayHdrData.Clear();
                    if (DisplayDtlData != null)
                        DisplayDtlData.Clear();
                }
            } finally {
                IsBusy = false;
            }
        }

        private async void LoadRollEnqGrpData(GetRollEnqRt _rt) {
            IsBusy = true;
            try {
                GetRollEnq_GrpRp _u = await _repository.GetRollEnq_Grp(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        RollEnqGrpData = new ObservableCollection<GetRollEnq_GrpResult>(_u.wLst.Where(q => q.wRecType == "H"));
                        DisplayHdrData = new ObservableCollection<object>(RollEnqGrpData);
                        //_UcPagerVM.RecordCount = RollEnqData.Where(q => q.wRecType == "H").Count();

                        RollEnqGrpDtlData = new ObservableCollection<GetRollEnq_GrpResult>(_u.wLst.Where(q => q.wRecType == "D"));
                        __isGrpData = true;

                        foreach (GetRollEnq_GrpResult _curr in _u.wLst.GroupBy(p => new { p.wCurCode }).Select(g => g.First()).ToList()) {
                            TotRollingTxt += (Func.GetValueByBase(_u.wLst.Where(q => q.wRecType == "H" && q.wCurCode == _curr.wCurCode).Sum(q => q.wTotRollAmt).Value)).ToString(ConstantString.STR_AMT_FORMAT_FOURZERO) + " " + _curr.wCurCode + " ";
                        }
                        foreach (GetRollEnq_GrpResult _curr in _u.wLst.GroupBy(p => new { p.wSettleCurrCode }).Select(g => g.First()).ToList()) {
                            TotRollingSettleTxt += _curr.wSettleCurrCode + " " + (Func.GetValueByBase(_u.wLst.Where(q => q.wRecType == "H" && q.wSettleCurrCode == _curr.wSettleCurrCode).Sum(q => q.wTotRollAmt).Value)).ToString(ConstantString.STR_AMT_FORMAT) + "    ";
                        }
                        TotRollingCount += _u.wLst.Where(q => q.wRecType == "H").Count().ToString();
                        HideColNum = IsShowSettleCurrCode ? "2" : "2,4";
                        HideHdrCols = IsShowSettleCurrCode ? "" : "3";
                        if (__spvm != null) {
                            __spvm.ShowShortSearchPanel();
                        }
                        //DisplayDtlData = new List<object>(RollEnqGrpDtlData);
                        //_UcDtlPagerVM.RecordCount = RollEnqGrpDtlData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                    } else {
                        //_UcPagerVM.RecordCount = 0;
                        if (RollEnqGrpData != null)
                            RollEnqGrpData.Clear();
                        if (RollEnqData != null)
                            RollEnqData.Clear();
                        if (DisplayHdrData != null)
                            DisplayHdrData.Clear();
                        if (DisplayDtlData != null)
                            DisplayDtlData.Clear();

                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                    if (RollEnqGrpData != null)
                        RollEnqGrpData.Clear();
                    if (RollEnqData != null)
                        RollEnqData.Clear();
                    if (DisplayHdrData != null)
                        DisplayHdrData.Clear();
                    if (DisplayDtlData != null)
                        DisplayDtlData.Clear();
                }

            } finally {
                IsBusy = false;
            }
        }


        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pActionType == "SEARCH_SECRET" && pFunctionCd == ViewModelCode.ROLLINGENQUIRY) {
                if (pParam.bType == "ShowNameColumn") VisNameColumn = true;
            }
        }



        private bool __isGrpData = false;

        private object _selectedRollEnq;
        public object selectedRollEnq {
            get { return _selectedRollEnq; }
            set {
                Set(() => selectedRollEnq, ref _selectedRollEnq, value);
                //Run_ResetCommand();
                SetRollEnqDtlData(selectedRollEnq);
            }
        }

        private decimal __sumRolling;
        public decimal sumRolling {
            get { return __sumRolling; }
            set {
                Set(() => sumRolling, ref __sumRolling, value);
            }
        }

        private string __TotRollingTxt;
        public string TotRollingTxt {
            get { return __TotRollingTxt; }
            set {
                Set(() => TotRollingTxt, ref __TotRollingTxt, value);
            }
        }

        private string __TotRollingSettleTxt;
        public string TotRollingSettleTxt {
            get { return __TotRollingSettleTxt; }
            set {
                Set(() => TotRollingSettleTxt, ref __TotRollingSettleTxt, value);
            }
        }
        private string __TotRollingCount;
        public string TotRollingCount {
            get { return __TotRollingCount; }
            set {
                Set(() => TotRollingCount, ref __TotRollingCount, value);
            }
        }

        private string __HideColNum;

        public string HideColNum {
            get { return __HideColNum; }
            set {
                Set(() => HideColNum, ref __HideColNum, value);
            }
        }

        private string __HideHdrCols;

        public string HideHdrCols {
            get { return __HideHdrCols; }
            set {
                Set(() => HideHdrCols, ref __HideHdrCols, value);
            }
        }

        public void SetRollEnqDtlData(object pRecord) {
            IsDtlBusy = true;
            try {
                if (__isGrpData) {
                    if (((GetRollEnq_GrpResult)pRecord) != null) {
                        DisplayDtlData = new ObservableCollection<object>(RollEnqGrpDtlData.Where(q => q.wAgentCodeIn == ((GetRollEnq_GrpResult)pRecord).wAgentCodeIn && q.wCurCode == ((GetRollEnq_GrpResult)pRecord).wCurCode).OrderBy(q => q.wDnAgentCode));
                        //_UcDtlPagerVM.RecordCount = RollEnqGrpDtlData.Where(q => q.wAgentCodeIn == ((GetRollEnq_GrpResult)pRecord).wAgentCodeIn && q.wCurCode == ((GetRollEnq_GrpResult)pRecord).wCurCode).Count();
                    }
                } else {
                    if (((GetRollEnqResult)pRecord) != null) {
                        DisplayDtlData = new ObservableCollection<object>(RollEnqDtlData.Where(q => q.wAgentCodeIn == ((GetRollEnqResult)pRecord).wAgentCodeIn && q.wCurCode == ((GetRollEnqResult)pRecord).wCurCode).OrderBy(q => q.wDate));
                        //_UcDtlPagerVM.RecordCount = RollEnqDtlData.Where(q => q.wAgentCodeIn == ((GetRollEnqResult)pRecord).wAgentCodeIn && q.wCurCode == ((GetRollEnqResult)pRecord).wCurCode).Count();
                    }
                }
            } finally {
                IsDtlBusy = false;
            }
        }

        //private UcPagerViewModel _UcPagerVM;

        //public UcPagerViewModel UcPagerVM {
        //    get {
        //        if (_UcPagerVM == null) {
        //            _UcPagerVM = new UcPagerViewModel();
        //            _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
        //        }
        //        return _UcPagerVM;
        //    }
        //}
        //void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
        //    switch (e.PropertyName) {
        //        case "PageNum":
        //        case "PageSize":
        //            LoadData();
        //            break;
        //    }
        //}

        //private UcPagerViewModel _UcDtlPagerVM;

        //public UcPagerViewModel UcDtlPagerVM {
        //    get {
        //        if (_UcDtlPagerVM == null) {
        //            _UcDtlPagerVM = new UcPagerViewModel();
        //            _UcDtlPagerVM.PropertyChanged += _UcDtlPagerVM_PropertyChanged;
        //        }
        //        return _UcPagerVM;
        //    }
        //}
        //void _UcDtlPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
        //    switch (e.PropertyName) {
        //        case "PageNum":
        //        case "PageSize":
        //            LoadData();
        //            break;
        //    }
        //}
        private void SetInitSearchPanel() {
            __spvm.UcCompanyVM.wCompNo = LoginInfo.wCompNo;
            __spvm.UcCompanyVM.wCageCodeIn = LoginInfo.wCageCodeIn;
            __spvm.UcDateVM.wYearMth = LoginInfo.wYearMth;
            __spvm.wCheckBox21 = "Y";

        }




        private void OnShowNameColumnCommand() {

            if (!VisNameColumn) {
                AuthorizedModel _Authorized = __Authorized;
                __Authorized = null;

                SearchStr = "轉碼查詢 - 戶口名字";
                Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.ROLLINGENQUIRY, bType = "ShowNameColumn" }, ViewModelCode.ROLLINGENQUIRY, _Authorized);

                SearchStr = "";

            }
        }
        #endregion


    }
}
