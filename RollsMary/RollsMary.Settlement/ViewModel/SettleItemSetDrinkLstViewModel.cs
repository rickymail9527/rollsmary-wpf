using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Settlement.Service;
using RollsMary.Settlement.SettlementService;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Settlement.ViewModel {
    public class SettleItemSetDrinkLstViewModel : ViewModelBase {

        public override void Cleanup() {
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            if (_spvm != null)
                _spvm.Cleanup();
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<SettleItemSetDrinkLstViewModel>(TypeKey);
        }

        #region properties
        private ISettlementRepository __repository;
        private string __periodCodeIn;
        private GetSettleItemDrinkSetResult __SettleItemSetDef;
        private GetSettleItemDrinkSetResult __SettleItemSet;
        List<SettleItemDrinkEx> __tempReult = new List<SettleItemDrinkEx>();
        #endregion
        public SettleItemSetDrinkLstViewModel(ISettlementRepository repository) {
            __repository = repository;
        }

        #region getter and Setter
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<SearchPanelModel>();
                    //地區
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.Company,
                        pCompIsShowAllCompany = false,
                        pCompIsShowComp = false,
                        pCompIsShowAllLocation = false,
                        pVisibility = true,
                        pSeq = 1,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                    //週期
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.Date,
                        pVisibility = true,
                        pSeq = 2,
                        pDateIsShowYearMth = true,
                        pDate_YearMthText = Lang.global_txtYearMth,
                        pParentPanel = ParentPanel.NormalPanel,
                    });
                    //戶口
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.AgentCode,
                        pVisibility = true,
                        pSeq = 3,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                    //連下線,單一
                    List<Option> options1 = new List<Option>();
                    options1.Add(new Option() { Key = "0", Title = Lang.txtWithDownLv });
                    options1.Add(new Option() { Key = "1", Title = Lang.global_txtStanda });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.UcList1,
                        pVisibility = true,
                        pSeq = 4,
                        pUcList_ItemList = options1,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                    //中文姓名
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.Text1,
                        pVisibility = true,
                        pSeq = 5,
                        pText_Text = Lang.global_txtCName,
                        pParentPanel = ParentPanel.AdvPanel
                    });
                    //英文姓名
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.Text2,
                        pVisibility = true,
                        pSeq = 6,
                        pText_Text = Lang.global_txtEName,
                        pParentPanel = ParentPanel.AdvPanel
                    });
                    //開戶日期-至
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.DateTimePeriod,
                        pVisibility = true,
                        pSeq = 7,
                        pDatePeriod_IsShowDateShift = false,
                        pDatePeriod_IsShowTime = false,
                        pDatePeriod_txtDatePeriod = Lang.wAgentCreateDate,
                        pParentPanel = ParentPanel.AdvPanel

                    });
                    //電話
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.Text3,
                        pVisibility = true,
                        pSeq = 8,
                        pText_Text = Lang.wTel,
                        pParentPanel = ParentPanel.AdvPanel
                    });
                    //主要語言
                    List<Option> options2 = RollsMary.Share.Global.OptionLst.MainLangTypeLst.OptionsCH;
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.UcList2,
                        pVisibility = true,
                        pSeq = 9,
                        pUcList_ItemListName = Lang.wLang1,
                        pUcList_ItemList = options2,
                        pUcList_ShowType = UcListShowType.ComboBox,
                        pParentPanel = ParentPanel.AdvPanel
                    });
                    //類型,所有/個別設定
                    List<Option> options3 = new List<Option>();
                    options3.Add(new Option() { Key = "", Title = Lang.txtAll });
                    options3.Add(new Option() { Key = "C", Title = Lang.txtIndividualSetting });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.UcList3,
                        pVisibility = true,
                        pSeq = 10,
                        pUcList_ItemList = options3,
                        pUcList_ItemListName = Lang.wTranType,
                        pParentPanel = ParentPanel.AdvPanel

                    });
                    //可累積月
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.Text4,
                        pVisibility = true,
                        pSeq = 11,
                        pText_Text = Lang.txtDrinkPeriod,
                        pParentPanel = ParentPanel.AdvPanel
                    });
                }
                _spvm.UcCompanyVM.wLocationText = Lang.txtArea;
                //2024-07-23 Osborn fix, OP#1323
                _spvm.UcCompanyVM.IsCurrCodeEnabled = true;
                return _spvm;
            }
        }

        private UcPagerViewModel _UcPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }

        private ObservableCollection<GetSettleItemDrinkSetResult> _SettleItemSetDefLst;
        public ObservableCollection<GetSettleItemDrinkSetResult> SettleItemSetDefLst { get { return _SettleItemSetDefLst; } set { Set(() => SettleItemSetDefLst, ref _SettleItemSetDefLst, value); } }

        private ObservableCollection<GetSettleItemDrinkSetResult> _SettleItemSetLst;
        public ObservableCollection<GetSettleItemDrinkSetResult> SettleItemSetLst { get { return _SettleItemSetLst; } set { Set(() => SettleItemSetLst, ref _SettleItemSetLst, value); } }

        private string _wPeriodSelect;
        public string wPeriodSelect { get { return _wPeriodSelect; } set { Set(() => wPeriodSelect, ref _wPeriodSelect, value); } }

        private bool _isDefBusy;
        public bool IsDefBusy { get { return _isDefBusy; } set { Set(() => IsDefBusy, ref _isDefBusy, value); } }



        #endregion

        #region ICommand

        private ICommand _ChkAllCommand;
        public ICommand ChkAllCommand {
            get {
                if (_ChkAllCommand == null) {
                    _ChkAllCommand = new RelayCommand<bool>(OnChkAllRecord);
                }
                return _ChkAllCommand;
            }
        }
        private ICommand _ChkCommand;
        public ICommand ChkCommand {
            get {
                if (_ChkCommand == null) {
                    _ChkCommand = new RelayCommand<bool>(OnChkRecord);
                }
                return _ChkCommand;
            }
        }


        public ICommand _DrinkPeriodChange;
        public ICommand DrinkPeriodChange {
            get {
                if (_DrinkPeriodChange == null) {
                    _DrinkPeriodChange = new RelayCommand<object>(DrinkPeriod_TextChanged);
                }
                return _DrinkPeriodChange;
            }
        }

        public ICommand _IndivdualDrinkPeriodChange;
        public ICommand IndivdualDrinkPeriodChange {
            get {
                if (_IndivdualDrinkPeriodChange == null) {
                    _IndivdualDrinkPeriodChange = new RelayCommand<object>(IndivdualDrinkPeriod_TextChanged);
                }
                return _IndivdualDrinkPeriodChange;
            }
        }


        #endregion

        #region public functions
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.SETTLEITEMSETDRINKLST;
            ModuleTitle = Lang.typeSETTLEITEMSETDRINKLST_Core;
            this.TitleName = Lang.typeSETTLEITEMSETDRINKLST_Core;
            base.Set_ViewModel();
        }

        public override void Run_ResetCommand() {
            _spvm.Reset();
            InitControl();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();
            __PageAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            LoadData();
            base.Run_SearchCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        public override void Preload() {
            if (!base.CheckRollingIsAllowToUseThisFunction()) {
                return;
            }
            InitControl();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }


        //AgentInfoLite已经改成Template
        //public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
        //    base.px_ProcessAction(pFunctionCd, pActionType, pParam);
        //    if (pParam.bData is GetSettleItemDrinkSetResult) {
        //        GetSettleItemDrinkSetResult _data = pParam.bData as GetSettleItemDrinkSetResult;

        //        CreatePopup_AgentSummary(_data.wAgentCodeIn);

        //    }
        //}

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetSettleItemDrinkSetResult>(pListView);
        //}
        #endregion

        #region private functions
        private void InitControl() {
            _spvm.UcList1VM.SelectedItem = _spvm.UcList1VM.ItemList.Where(e => e.Key == "0").FirstOrDefault();
            _spvm.UcList3VM.SelectedItem = _spvm.UcList3VM.ItemList.Where(e => e.Key == "C").FirstOrDefault();
        }

        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    if (SearchStr_Org != _spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadDataSet();
                    }
                    break;
            }
        }

        private void LoadData() {
            SearchStr_Org = _spvm.GetSearchStr();
            //LoadDataSet();
            _UcPagerVM.PageNum = 1;
            LoadDataSetDef();
        }

        private async void LoadDataSetDef() {
            IsDefBusy = true;
            int __pxCompNo = 0;
            __pxCompNo = (int)_spvm.UcCompanyVM.wCompNo;
            __periodCodeIn = GetPeriodCodeIn();
            string __rollTypeCode = "C";
            GetSettleItemDrinkSetRt _rt = new GetSettleItemDrinkSetRt() {
                pCompNo = __pxCompNo,
                pYearMth = _spvm.UcDateVM.wYearMth,
                pRollTypeCode = __rollTypeCode,
                pType = "D",
                pStatus = "",
                pAgentCodeIn = "",
                pAgentSrcMode = "0",
                pAgentCName = "",
                pAgentEName = "",
                pTel = "",
                pLang = "",
                pOpenFrDate = null,
                pOpenToDate = null,
                pDrinkPeriod = -1,
                pLineGrp = LoginInfo.wLineGrp,
                bPageNum = 1,
                bPageSize = Int32.MaxValue
            };
            GetSettleItemDrinkSetRp _u = await __repository.GetSettleItemDrinkSet(_rt);
            if (_u.wRecordCount > 0) {
                SettleItemSetDefLst = new ObservableCollection<GetSettleItemDrinkSetResult>(_u.wLst);
            } else {
                if (SettleItemSetDefLst != null) {
                    SettleItemSetDefLst.Clear();
                }
            }
            IsDefBusy = false;
        }

        private async void LoadDataSet() {
            try {
                IsBusy = true;
                int __pxCompNo = 0;
                //如果進行分頁并本頁有修改記錄就將記錄保存在_tempResult集合中
                if (SettleItemSetLst != null) {
                    foreach (var item in SettleItemSetLst.Where(e => e.wIsModify == "Y")) {
                        if (__tempReult.Where(e => e.RowID == item.RowID).Any()) {
                            var old = __tempReult.Where(e => e.RowID == item.RowID).FirstOrDefault();
                            __tempReult.Remove(old);
                            __tempReult.Add(item.CastWithPropertyNames<SettleItemDrinkEx>());
                        } else {
                            __tempReult.Add(item.CastWithPropertyNames<SettleItemDrinkEx>());
                        }
                    }
                }
                __pxCompNo = (int)_spvm.UcCompanyVM.wCompNo;
                __periodCodeIn = GetPeriodCodeIn();
                string __rollTypeCode = "C";
                string _status = _spvm.UcList3VM.SelectedItem.Key;
                string _agentCodeIn = (_spvm.UcAgentCodeVM.wAgentCodeIn != null) ? _spvm.UcAgentCodeVM.wAgentCodeIn : "";
                string _agentSrcMode = (_spvm.UcList1VM.SelectedItem.Key == "0" || _agentCodeIn == "") ? "0" : _spvm.UcList1VM.SelectedItem.Key == "1" ? "1" : "2";
                string _agentCName = _spvm.wText1;
                string _agentEName = _spvm.wText2;
                string _tel = _spvm.wText3;
                string _lang = _spvm.UcList2VM.SelectedItem.Key ?? "";
                DateTime? _frDate = _spvm.UcDateTimePeriodVM.wFmDate;
                DateTime? _toDate = _spvm.UcDateTimePeriodVM.wToDate;
                decimal _drinkPeriod;
                if (!Decimal.TryParse(_spvm.wText4, out _drinkPeriod))
                    _drinkPeriod = -1;

                wPeriodSelect = _spvm.UcDateVM.wYear + "/" + _spvm.UcDateVM.wMonth;
                GetSettleItemDrinkSetRt _rt = new GetSettleItemDrinkSetRt() {
                    pCompNo = __pxCompNo,
                    pYearMth = _spvm.UcDateVM.wYearMth,
                    pRollTypeCode = __rollTypeCode,
                    pType = "I",
                    pStatus = _status,
                    pAgentCodeIn = _agentCodeIn,
                    pAgentSrcMode = _agentSrcMode,
                    pAgentCName = _agentCName,
                    pAgentEName = _agentEName,
                    pTel = _tel,
                    pLang = _lang,
                    pOpenFrDate = _frDate,
                    pOpenToDate = _toDate,
                    pDrinkPeriod = _drinkPeriod,
                    pLineGrp = LoginInfo.wLineGrp,
                    bPageSize = UcPagerVM.PageSize,
                    bPageNum = UcPagerVM.PageNum
                };
                GetSettleItemDrinkSetRp _u = await __repository.GetSettleItemDrinkSet(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        SettleItemSetLst = new ObservableCollection<GetSettleItemDrinkSetResult>(_u.wLst);
                        UcPagerVM.RecordCount = SettleItemSetLst.FirstOrDefault().wCnt ?? 0;
                        if (SettleItemSetLst.Count > 0)
                            _spvm.ShowShortSearchPanel();
                    } else {
                        if (SettleItemSetLst != null) {
                            SettleItemSetLst.Clear();
                        }
                        UcPagerVM.RecordCount = 0;
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy = false;
            }
        }

        //private string GetPeriodCodeIn() {
        //    string __periodCodeIn = LoginInfo.wPeriodCodeIn;
        //    if (!String.IsNullOrEmpty(_spvm.UcDateVM.wYear) && !String.IsNullOrEmpty(_spvm.UcDateVM.wMonth)) {
        //        string __year = _spvm.UcDateVM.wYear.ToString();
        //        string __month = _spvm.UcDateVM.wMonth.ToString();

        //        __periodCodeIn = LoginInfo.wCompNo.ToString() + "_" + __year + __month + "_00";

        //    }
        //    return __periodCodeIn;
        //}
        //AgentInfoLite已经改成Template
        //private void AgentInfoLiteData(object pRecord) {
        //    Check_ActionCodeProcess(ActionType.EDIT.ToString(), new ModelBase() { bData = (GetSettleItemDrinkSetResult)pRecord, bActionType = ActionType.EDIT });
        //}

        private string GetPeriodCodeIn() {
            DateTime _cutOff = new DateTime(2017, 03, 31, 7, 59, 59);

            string _codeIn = "";
            string _cageCode = "_00";

            if (System.DateTime.Now > _cutOff)
                _cageCode = "_" + LoginInfo.wCageCode;

            string __periodCodeIn = LoginInfo.wCompNo.ToString() + "_" + _spvm.UcDateVM.wYear + _spvm.UcDateVM.wMonth + _cageCode;
            string[] _periodCodeInAry = __periodCodeIn.Split("_".ToCharArray(), StringSplitOptions.RemoveEmptyEntries);
            _periodCodeInAry[0] = _spvm.UcCompanyVM.wCompNo.ToString();
            _codeIn = string.Join("_", _periodCodeInAry);
            return _codeIn;

        }


        private void OnChkAllRecord(bool flag) {
            if (SettleItemSetLst != null) {
                foreach (GetSettleItemDrinkSetResult obj in SettleItemSetLst) {
                    // Check, Can Pay, Can Bill
                    string str = "|O|OC|CC|";
                    string subStr = "|" + obj.wDrinkStatus + "|";
                    if (str.Contains(subStr)) {
                        obj.wConfirm = flag ? 1 : 0;
                        // __settleSet.wDrinkStatus = (__settleSet.wDrinkStatus == "OC" && isCheck == true) ? "CC" : "OC";
                        //obj.wDrinkStatus = (flag && obj.wDrinkStatus == 'O')? 'C' : 'O';--wDrinkStatus 永遠不可能為OC所有此代碼不可能執行
                    }
                }
            }
        }

        private void OnChkRecord(bool flag) {
            if (__SettleItemSet != null) {
                __SettleItemSet.wConfirm = flag ? 1 : 0;
                __SettleItemSet.wDrinkStatus = flag ? 'C' : 'O';
            }
        }

        private void DrinkPeriod_TextChanged(object pData) {
            __SettleItemSetDef = pData as GetSettleItemDrinkSetResult;
            if (__SettleItemSetDef != null) {
                __SettleItemSetDef.wPeriodCodeIn = __periodCodeIn;
                __SettleItemSetDef.wDrinkStatus = 'C';
                __SettleItemSetDef.wIsModify = "Y";
            }
        }

        private void IndivdualDrinkPeriod_TextChanged(object pData) {
            __SettleItemSet = pData as GetSettleItemDrinkSetResult;
            if (__SettleItemSet != null) {
                __SettleItemSet.wPeriodCodeIn = __periodCodeIn;
                __SettleItemSet.wDrinkStatus = (__SettleItemSet.wConfirm == 1) ? 'C' : 'O';
                __SettleItemSet.wIsModify = "Y";
            }
        }

        private async void SaveData() {
            //將兩個集合中的數據全部放在同一個集合中進行更新
            bool _saveSuccess = false;
            try {
                IsBusy = true;

                if (SettleItemSetDefLst != null) {
                    foreach (var item in SettleItemSetDefLst.Where(e => e.wIsModify == "Y")) {
                        if (__tempReult.Where(e => e.RowID == item.RowID).Any()) {
                            var old = __tempReult.Where(e => e.RowID == item.RowID).FirstOrDefault();
                            __tempReult.Remove(old);
                            __tempReult.Add(item.CastWithPropertyNames<SettleItemDrinkEx>());
                        } else {
                            __tempReult.Add(item.CastWithPropertyNames<SettleItemDrinkEx>());
                        }
                    }
                }
                if (SettleItemSetLst != null) {
                    foreach (var item in SettleItemSetLst.Where(e => e.wIsModify == "Y")) {
                        if (__tempReult.Where(e => e.RowID == item.RowID).Any()) {
                            var old = __tempReult.Where(e => e.RowID == item.RowID).FirstOrDefault();
                            __tempReult.Remove(old);
                            __tempReult.Add(item.CastWithPropertyNames<SettleItemDrinkEx>());
                        } else {
                            __tempReult.Add(item.CastWithPropertyNames<SettleItemDrinkEx>());
                        }
                    }
                }
                //如果tempReult表裡面有記錄則進行保存操作
                if (__tempReult.Count > 0) {
                    SetSettleItemDrinkSetRt _rt = new SetSettleItemDrinkSetRt() {
                        pData = __tempReult.ToArray(),
                        pMainCompNo = LoginInfo.wCompMainNo,
                        pUpdBy = base.UpdateUserRid ?? 0
                    };
                    string _rtn = await __repository.SetSettleItemDrinkSet(_rt);
                    if (_rtn == "OK") {
                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                        _saveSuccess = true;

                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn);
                    }

                }
            } finally {
                if (_saveSuccess) {
                    __tempReult.Clear();
                    SettleItemSetLst.Clear();
                    LoadData();
                } else {
                    IsBusy = false;
                }
            }
        }


        #endregion
    }
}
