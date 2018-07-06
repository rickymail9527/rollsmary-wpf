using RollsMary.Accounting.AccountingService;
using RollsMary.Accounting.Service;
using RollsMary.Accounting.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Base.Model;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;

using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System;
using RollsMary.Share.Models;
using System.Windows.Controls;
using System.Collections.Specialized;
using System.Windows;

namespace RollsMary.Accounting.ViewModel {
    public class MiscDtlViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<MiscDtlViewModel>(TypeKey);
        }

        #region private properties

        private IAccountingRepository __repository = new AccountingRepository();
        private string __curYearMth = "";
        private string __curLocationGrp = "";
        private string __curLocationGrpName = "";
        private string __showType = "";
        private List<MultipleSelection<string>> __CompNoXMLKeys;
        private List<MultipleSelection<string>> __MiscItemXMLKeys;
        #endregion

        #region Constructor
        public MiscDtlViewModel() {

        }
        #endregion Constructor

        #region public function
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.MISCDTL;
            base.Set_ViewModel();
        }

        public override void Preload() {
            if (ParamIn != null && ParamIn.bData != null) {
                __showType = ParamIn.bType;
                if (__showType == "LOCATION") {
                    GetAccountingMiscLstResult _rc = new GetAccountingMiscLstResult();
                    _rc = (GetAccountingMiscLstResult)ParamIn.bData;
                    __curLocationGrp = _rc.wLocationGrp;
                    __curLocationGrpName = _rc.wLocationName + " - ";
                    __curYearMth = _rc.wYearMth;
                    IsVisLocation = Visibility.Visible;
                    IsVisGroup = Visibility.Collapsed;
                    LoadMiscTitle();
                    LoadSearchPanelData();
                } else {
                    GetAccountingMiscLstByGrpResult _rc = new GetAccountingMiscLstByGrpResult();
                    _rc = (GetAccountingMiscLstByGrpResult)ParamIn.bData;
                    __curLocationGrp = "";
                    __curLocationGrpName = "";
                    __curYearMth = _rc.wYearMth;
                    IsVisLocation = Visibility.Collapsed;
                    IsVisGroup = Visibility.Visible;
                    LoadMiscTitle();
                }

                SetDtlTitleName(Lang.typeMISCDTL_Core + ": " + __curLocationGrpName + __curYearMth.Substring(0, 4) + Lang.wYear + __curYearMth.Substring(4, 2) + Lang.wMonth);

                LoadData();
            }
            IsInitState = false;
            base.Preload();
        }

        public override void Run_ResetCommand() {
            SearchPanelVM?.Reset();
            GetFilterResult(false);
            LoadMiscTitle();
            LoadData();
        }

        public override void Run_SearchCommand() {
            SearchStr = SearchPanelVM.GetSearchStr();
            GetFilterResult(false);
            LoadMiscTitle();
            LoadData();
            _spvm.ShowShortSearchPanel();
        }

        private void GetFilterResult(bool pIsInit) {
            __CompNoXMLKeys = new List<MultipleSelection<string>>();
            __MiscItemXMLKeys = new List<MultipleSelection<string>>();

            if (!pIsInit) {
                _spvm.UcList1VM.ItemList.Where(obj => obj.IsSelected == true).ToList().ForEach(obj => { __CompNoXMLKeys.Add(new MultipleSelection<string>() { SelectionItem = obj.Key }); });
                _spvm.UcList2VM.ItemList.Where(obj => obj.IsSelected == true).ToList().ForEach(obj => { __MiscItemXMLKeys.Add(new MultipleSelection<string>() { SelectionItem = obj.Key }); });

            }
        }
        public override bool Before_SearchCommand() {
            int _row = 0;
            int _col = 0;
            bool _changed = false;
            if (AccountingMiscList_Old != null && AccountingMiscList != null) {
                foreach (MiscRowItemModel _rc in AccountingMiscList_Old.ToList()) {
                    _col = 0;
                    foreach (MiscColumnItemModel _rcDtl in AccountingMiscList[_row].ItemList.ToList()) {
                        if (_rcDtl.wAmt != AccountingMiscList_Old[_row].ItemList[_col].wAmt) {
                            _changed = true;
                            break;
                        }
                        _col++;
                    }
                    if (_changed)
                        break;
                    _row++;
                }
            } else if (AccountingMiscListBySpecial_Old != null && AccountingMiscListBySpecial != null) {
                foreach (MiscRowItemModel _rc in AccountingMiscListBySpecial_Old.ToList()) {
                    _col = 0;
                    foreach (MiscColumnItemModel _rcDtl in AccountingMiscListBySpecial[_row].ItemList.ToList()) {
                        if (_rcDtl.wAmt != AccountingMiscListBySpecial_Old[_row].ItemList[_col].wAmt) {
                            _changed = true;
                            break;
                        }
                        _col++;
                    }
                    if (_changed)
                        break;
                    _row++;
                }
            }

            if (_changed) {
                if (!ShowDialogMessage(Lang.msg_DataChanged_IsDiscard, DialogType.Confirm)) {
                    return false;
                }
            }
            return base.Before_SearchCommand();
        }
        public override bool Before_SaveCommand() {
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            try {
                bool isNoError = SaveData(PageActionType);
                if (isNoError) {
                    if (PageActionType == ActionType.INSERT) {
                        PageActionType = ActionType.EDIT;
                    }
                    LoadData();
                    //else {
                    //    Run_CloseCommand();
                    //}                    
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Accounting Misc. Detail", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }

        #endregion



        #region getter and setter
        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();

                    _spvm.SearchPanelModel.Add(
                     new SearchPanelModel {
                         pName = "pCompany",
                         pControl = SearchControl.UcList1,
                         pSeq = 1,
                         pVisibility = true,
                         pParentPanel = ParentPanel.NormalPanel,
                         pUcList_ItemList = new List<Option>(),  //  SearchCompanyLst.ToList(),
                         pUcList_ItemListName = Lang.wLocation,
                         pUcList_SelectionMode = SelectionMode.Multiple,
                         pUcList_ShowType = UcListShowType.ListBox
                     });
                    _spvm.SearchPanelModel.Add(
                    new SearchPanelModel {
                        pName = "pItem",
                        pControl = SearchControl.UcList2,
                        pSeq = 2,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ItemList = new List<Option>(),  // SearchMiscItemLst.ToList(),
                        pUcList_ItemListName = Lang.global_txtMiscType,
                        pUcList_SelectionMode = SelectionMode.Multiple,
                        pUcList_ShowType = UcListShowType.ListBox
                    });
                }
                _spvm.ShowShortSearchPanel();
                return _spvm;
            }
        }

        private Visibility _IsVisLocation = Visibility.Collapsed;
        public Visibility IsVisLocation {
            get { return _IsVisLocation; }
            set {
                Set(() => IsVisLocation, ref _IsVisLocation, value);
            }
        }

        private Visibility _IsVisGroup = Visibility.Collapsed;
        public Visibility IsVisGroup {
            get { return _IsVisGroup; }
            set {
                Set(() => IsVisGroup, ref _IsVisGroup, value);
            }
        }

        private List<Option> __SearchCompanyLst;
        public List<Option> SearchCompanyLst {
            get { return __SearchCompanyLst; }
            set { Set(() => SearchCompanyLst, ref __SearchCompanyLst, value); }
        }

        private List<Option> __SearchMiscItemLst;
        public List<Option> SearchMiscItemLst {
            get { return __SearchMiscItemLst; }
            set { Set(() => SearchMiscItemLst, ref __SearchMiscItemLst, value); }
        }

        private ObservableCollection<GetAccountingMiscItemResult> _MiscItemLst;
        public ObservableCollection<GetAccountingMiscItemResult> MiscItemLst {
            get {
                return _MiscItemLst;
            }
            set {
                Set(() => MiscItemLst, ref _MiscItemLst, value);
            }
        }

        private ObservableCollection<GetAccountingMiscItemResult> _FilterMiscItemLst;
        public ObservableCollection<GetAccountingMiscItemResult> FilterMiscItemLst {
            get {
                return _FilterMiscItemLst;
            }
            set {
                Set(() => FilterMiscItemLst, ref _FilterMiscItemLst, value);
            }
        }

        private ObservableCollection<MiscRowItemModel> _AccountingMiscTitle;

        public ObservableCollection<MiscRowItemModel> AccountingMiscTitle {
            get { return _AccountingMiscTitle; }
            set {
                Set(() => AccountingMiscTitle, ref _AccountingMiscTitle, value);
            }
        }

        private ObservableCollection<MiscRowItemModel> _AccountingMiscList;

        public ObservableCollection<MiscRowItemModel> AccountingMiscList {
            get { return _AccountingMiscList; }
            set {
                Set(() => AccountingMiscList, ref _AccountingMiscList, value);
                RaisePropertyChanged("AccountingMiscList");
            }
        }

        private ObservableCollection<MiscRowItemModel> _AccountingMiscListBySpecial;

        public ObservableCollection<MiscRowItemModel> AccountingMiscListBySpecial {
            get { return _AccountingMiscListBySpecial; }
            set {
                Set(() => AccountingMiscListBySpecial, ref _AccountingMiscListBySpecial, value);
                RaisePropertyChanged("AccountingMiscListBySpecial");
            }
        }

        private ObservableCollection<MiscRowItemModel> _AccountingMiscListBySpecial_Old;

        public ObservableCollection<MiscRowItemModel> AccountingMiscListBySpecial_Old {
            get { return _AccountingMiscListBySpecial_Old; }
            set {
                Set(() => AccountingMiscListBySpecial_Old, ref _AccountingMiscListBySpecial_Old, value);
                RaisePropertyChanged("AccountingMiscListBySpecial_Old");
            }
        }

        private ObservableCollection<MiscRowItemModel> _AccountingMiscListByGroup;

        public ObservableCollection<MiscRowItemModel> AccountingMiscListByGroup {
            get { return _AccountingMiscListByGroup; }
            set {
                Set(() => AccountingMiscListByGroup, ref _AccountingMiscListByGroup, value);
                RaisePropertyChanged("AccountingMiscListByGroup");
            }
        }

        private ObservableCollection<MiscRowItemModel> _AccountingMiscList_Old;
        public ObservableCollection<MiscRowItemModel> AccountingMiscList_Old {
            get { return _AccountingMiscList_Old; }
            set {
                Set(() => AccountingMiscList_Old, ref _AccountingMiscList_Old, value);
                RaisePropertyChanged("AccountingMiscList_Old");
            }
        }

        private ObservableCollection<MiscRowItemModel> _AccountingMiscListByGroup_Old;
        public ObservableCollection<MiscRowItemModel> AccountingMiscListByGroup_Old {
            get { return _AccountingMiscListByGroup_Old; }
            set {
                Set(() => AccountingMiscList_Old, ref _AccountingMiscListByGroup_Old, value);
                RaisePropertyChanged("AccountingMiscListByGroup_Old");
            }
        }


        #endregion

        #region private function

        private void LoadMiscTitle() {
            GetAccountingMiscItemRp _u = __repository.GetAccountingMiscItem(new GetAccountingMiscItemRt { pGroup = "MISC", pLocationGrp = __curLocationGrp, pYearMth = __curYearMth, pStatus = 'A' });
            if (_u.wRecordCount > 0 && _u.msg == "OK") {
                AccountingMiscTitle = new ObservableCollection<MiscRowItemModel>();
                MiscItemLst = new ObservableCollection<GetAccountingMiscItemResult>(_u.wLst);
                ObservableCollection<MiscColumnItemModel> _titleColumns = new ObservableCollection<MiscColumnItemModel>();
                foreach (var item in MiscItemLst.Where(q => q.wType == "MISC").OrderBy(s => s.wSeqNo)) {
                    if (__MiscItemXMLKeys != null && __MiscItemXMLKeys.Count > 0) {
                        if (__MiscItemXMLKeys.Where(q => q.SelectionItem == item.RowID.ToString()).Any()) {
                            _titleColumns.Add(new MiscColumnItemModel() { wCompNo = 0, wAccountingMiscItemRid = 0, wItemCName = item.wItemCName, wAmt = 0 });
                        }
                    } else {
                        _titleColumns.Add(new MiscColumnItemModel() { wCompNo = 0, wAccountingMiscItemRid = 0, wItemCName = item.wItemCName, wAmt = 0 });
                    }
                }
                AccountingMiscTitle.Add(new MiscRowItemModel() { wCompNo = 0, wCompName = "", ItemList = _titleColumns });
            }
        }
        private void LoadSearchPanelData() {
            SearchCompanyLst = new List<Option>();
            SearchMiscItemLst = new List<Option>();
            GetAccountingMiscRp _u = __repository.GetAccountingMisc(new GetAccountingMiscRt { pGroup = "MISC", pLocationGrp = __curLocationGrp, pYearMth = __curYearMth, pStatus = 'A', pIsReport = 'N' });
            if (_u.wRecordCount > 0 && _u.msg == "OK") {
                List<GetAccountingMiscResult> _miscLst = _u.wLst.ToList();
                var _grpLst = _miscLst.Where(q => q.wLocationGrp != "").GroupBy(x => new { x.wCompNo, x.wCompName, x.wSortSeq })
                     .Select(cl => new {
                         wCompNo = cl.First().wCompNo,
                         wCompName = cl.First().wCompName,
                         wSortSeq = cl.First().wSortSeq
                     }).ToList();
                foreach (var _rc in _grpLst.OrderBy(s => s.wSortSeq).ToList()) {
                    SearchCompanyLst.Add(new Option() { Key = _rc.wCompNo.ToString(), Title = _rc.wCompName });
                }
            }
            _spvm.UcList1VM.ItemList = SearchCompanyLst;
            if (MiscItemLst != null) {
                foreach (var item in MiscItemLst.Where(q => q.wType == "MISC").OrderBy(s => s.wSeqNo)) {
                    SearchMiscItemLst.Add(new Option() { Key = item.RowID.ToString(), Title = item.wItemCName });
                }
            }
            _spvm.UcList2VM.ItemList = SearchMiscItemLst;
        }

        private void LoadData() {
            IsBusy = true;
            try {

                GetAccountingMiscRp _u = __repository.GetAccountingMisc(new GetAccountingMiscRt { pGroup = "MISC", pLocationGrp = __curLocationGrp, pYearMth = __curYearMth, pStatus = 'A', pIsReport = 'N' });
                if (_u.wRecordCount > 0 && _u.msg == "OK") {

                    AccountingMiscList = new ObservableCollection<MiscRowItemModel>();


                    List<GetAccountingMiscResult> _miscLst = new List<GetAccountingMiscResult>();
                    if (__CompNoXMLKeys != null && __CompNoXMLKeys.Count > 0) {
                        foreach (GetAccountingMiscResult _rc in _u.wLst.Where(q => q.wCompNo > 0).ToList()) {
                            if (__CompNoXMLKeys.Where(q => q.SelectionItem == _rc.wCompNo.ToString()).Any()) {
                                _miscLst.Add(_rc);
                            }
                        }
                    } else {
                        _miscLst = _u.wLst.Where(q => q.wCompNo > 0).ToList();
                    }
                    var _grpLst = _miscLst.GroupBy(x => new { x.wCompNo, x.wCompName, x.wCurrCode, x.wRollType, x.wSortSeq })
                               .Select(cl => new {
                                   wCompNo = cl.First().wCompNo,
                                   wCompName = cl.First().wCompName,
                                   wCurrCode = cl.First().wCurrCode,
                                   wRollType = cl.First().wRollType,
                                   wSortSeq = cl.First().wSortSeq
                               }).ToList();

                    //string _strFormat = "";
                    if (__showType == "LOCATION") {
                        foreach (var _row in _grpLst.OrderBy(s => s.wSortSeq).ThenBy(t => t.wCurrCode)) {
                            ObservableCollection<MiscColumnItemModel> _titleColumns = new ObservableCollection<MiscColumnItemModel>();
                            foreach (var item in MiscItemLst.Where(q => q.wType == "MISC").OrderBy(s => s.wSeqNo)) {
                                decimal _value = 0;
                                long _rid = 0;
                                if (__MiscItemXMLKeys != null && __MiscItemXMLKeys.Count > 0) {
                                    if (__MiscItemXMLKeys.Where(q => q.SelectionItem == item.RowID.ToString()).Any()) {
                                        _value = _miscLst.Where(q => q.wCompNo == _row.wCompNo && q.wAccountingMiscItemRid == item.RowID && q.wCurrCode == _row.wCurrCode && q.wRollType == _row.wRollType).Select(s => s.wAmt).FirstOrDefault();
                                        _rid = _miscLst.Where(q => q.wCompNo == _row.wCompNo && q.wAccountingMiscItemRid == item.RowID && q.wCurrCode == _row.wCurrCode && q.wRollType == _row.wRollType).Select(s => s.RowID).FirstOrDefault();
                                        //      _strFormat = item.wItemCd.Contains("FXRATE") ? Share.Global.Constants.ConstantString.STR_RATE_FORMAT : Share.Global.Constants.ConstantString.STR_AMT_FORMAT_PART_NOPOINT;
                                        _titleColumns.Add(new MiscColumnItemModel() { wRid = _rid, wCompNo = _row.wCompNo, wAccountingMiscItemRid = item.RowID, wItemCName = "", wCurrCode = _row.wCurrCode, wRollType = _row.wRollType, wAmt = _value });
                                    }
                                } else {
                                    _value = _miscLst.Where(q => q.wCompNo == _row.wCompNo && q.wAccountingMiscItemRid == item.RowID && q.wCurrCode == _row.wCurrCode && q.wRollType == _row.wRollType).Select(s => s.wAmt).FirstOrDefault();
                                    _rid = _miscLst.Where(q => q.wCompNo == _row.wCompNo && q.wAccountingMiscItemRid == item.RowID && q.wCurrCode == _row.wCurrCode && q.wRollType == _row.wRollType).Select(s => s.RowID).FirstOrDefault();
                                    //    _strFormat = item.wItemCd.Contains("FXRATE") ? Share.Global.Constants.ConstantString.STR_RATE_FORMAT : Share.Global.Constants.ConstantString.STR_AMT_FORMAT_PART_NOPOINT;
                                    _titleColumns.Add(new MiscColumnItemModel() { wRid = _rid, wCompNo = _row.wCompNo, wAccountingMiscItemRid = item.RowID, wItemCName = "", wCurrCode = _row.wCurrCode, wRollType = _row.wRollType, wAmt = _value });
                                }

                            }
                            AccountingMiscList.Add(new MiscRowItemModel() { wCompNo = _row.wCompNo, wCurrCode = _row.wCurrCode, wCompName = _row.wCompName, ItemList = _titleColumns });
                        }

                        // 客人數/員工數     or 單一 Item                        
                        AccountingMiscListBySpecial = new ObservableCollection<MiscRowItemModel>();
                        foreach (var item in MiscItemLst.Where(q => q.wType == "EXPENSEBAG" || q.wType == "SINGLE_COLUMN").OrderBy(s => s.wSeqNo)) {
                            ObservableCollection<MiscColumnItemModel> _titleColumns = new ObservableCollection<MiscColumnItemModel>();
                            decimal _value = 0;
                            long _rid = 0;
                            string _currCode = "";
                            if (_u.wLst.Where(q => q.wAccountingMiscItemRid == item.RowID).Any()) {
                                _value = _u.wLst.Where(q => q.wAccountingMiscItemRid == item.RowID).Select(s => s.wAmt).FirstOrDefault();
                                _rid = _u.wLst.Where(q => q.wAccountingMiscItemRid == item.RowID).Select(s => s.RowID).FirstOrDefault();
                                _currCode = _u.wLst.Where(q => q.wAccountingMiscItemRid == item.RowID).Select(s => s.wCurrCode).FirstOrDefault();
                                //  _strFormat = Share.Global.Constants.ConstantString.STR_AMT_FORMAT_PART_NOPOINT;
                                _titleColumns.Add(new MiscColumnItemModel() { wRid = _rid, wCompNo = 0, wAccountingMiscItemRid = item.RowID, wItemCName = "", wCurrCode = _currCode, wRollType = "", wAmt = _value });
                            }
                            AccountingMiscListBySpecial.Add(new MiscRowItemModel() { wCompNo = 0, wCurrCode = "HKD", wCompName = item.wItemCName, ItemList = _titleColumns });
                        }

                    } else {
                        // 已扣過期M(歸股東) / 扣過期M(歸公司)  ........
                        AccountingMiscListByGroup = new ObservableCollection<MiscRowItemModel>();
                        foreach (var item in MiscItemLst.Where(q => q.wLocationGrp == "").OrderBy(s => s.wSeqNo)) {
                            ObservableCollection<MiscColumnItemModel> _titleColumns = new ObservableCollection<MiscColumnItemModel>();
                            decimal _value = 0;
                            long _rid = 0;
                            if (_u.wLst.Where(q => q.wAccountingMiscItemRid == item.RowID).Any()) {
                                _value = _u.wLst.Where(q => q.wAccountingMiscItemRid == item.RowID).Select(s => s.wAmt).FirstOrDefault();
                                _rid = _u.wLst.Where(q => q.wAccountingMiscItemRid == item.RowID).Select(s => s.RowID).FirstOrDefault();
                                //  _strFormat = Share.Global.Constants.ConstantString.STR_AMT_FORMAT_PART_NOPOINT;
                                _titleColumns.Add(new MiscColumnItemModel() { wRid = _rid, wCompNo = 0, wAccountingMiscItemRid = item.RowID, wItemCName = "", wCurrCode = "HKD", wRollType = "", wAmt = _value });
                            }
                            AccountingMiscListByGroup.Add(new MiscRowItemModel() { wCompNo = 0, wCurrCode = "HKD", wCompName = item.wItemCName, ItemList = _titleColumns });
                        }
                    }
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Accounting Misc. Details(Load)", ParamIn.bActionType.ToString(), ex.Message));
                IsBusy = false;
            } finally {
                IsBusy = false;
                AccountingMiscList_Old = new ObservableCollection<MiscRowItemModel>();
                AccountingMiscListBySpecial_Old = new ObservableCollection<MiscRowItemModel>();
                AccountingMiscListByGroup_Old = new ObservableCollection<MiscRowItemModel>();
                if (__showType == "LOCATION") {
                    foreach (var _rc in AccountingMiscList) {
                        MiscRowItemModel _rec = new MiscRowItemModel();
                        MiscColumnItemModel _recDtl = new MiscColumnItemModel();
                        _rec = (MiscRowItemModel)Utils.CloneObject(_rc);
                        ObservableCollection<MiscColumnItemModel> _titleColumns = new ObservableCollection<MiscColumnItemModel>();
                        foreach (var _dtl in _rc.ItemList) {
                            _recDtl = (MiscColumnItemModel)Utils.CloneObject(_dtl);
                            _titleColumns.Add(_recDtl);
                        }
                        _rec.ItemList = _titleColumns;
                        AccountingMiscList_Old.Add(_rec);
                    }
                    foreach (var _rc in AccountingMiscListBySpecial) {
                        MiscRowItemModel _rec = new MiscRowItemModel();
                        MiscColumnItemModel _recDtl = new MiscColumnItemModel();
                        _rec = (MiscRowItemModel)Utils.CloneObject(_rc);
                        ObservableCollection<MiscColumnItemModel> _titleColumns = new ObservableCollection<MiscColumnItemModel>();
                        foreach (var _dtl in _rc.ItemList) {
                            _recDtl = (MiscColumnItemModel)Utils.CloneObject(_dtl);
                            _titleColumns.Add(_recDtl);
                        }
                        _rec.ItemList = _titleColumns;
                        AccountingMiscListBySpecial_Old.Add(_rec);
                    }
                } else {
                    foreach (var _rc in AccountingMiscListByGroup) {
                        MiscRowItemModel _rec = new MiscRowItemModel();
                        MiscColumnItemModel _recDtl = new MiscColumnItemModel();
                        _rec = (MiscRowItemModel)Utils.CloneObject(_rc);
                        ObservableCollection<MiscColumnItemModel> _titleColumns = new ObservableCollection<MiscColumnItemModel>();
                        foreach (var _dtl in _rc.ItemList) {
                            _recDtl = (MiscColumnItemModel)Utils.CloneObject(_dtl);
                            _titleColumns.Add(_recDtl);
                        }
                        _rec.ItemList = _titleColumns;
                        AccountingMiscListByGroup_Old.Add(_rec);
                    }
                }
            }
            //UpdateRefNum();

        }

        private bool SaveData(ActionType _actionType) {

            try {
                List<GetAccountingMiscResult> _lst = new List<GetAccountingMiscResult>();
                GetAccountingMiscResult _rc = new GetAccountingMiscResult();
                if (__showType == "LOCATION") {
                    foreach (MiscRowItemModel _rec in AccountingMiscList.ToList()) {
                        foreach (MiscColumnItemModel _itemLst in _rec.ItemList.ToList()) {
                            _rc = new GetAccountingMiscResult();
                            _rc.RecordState = _itemLst.wRid == 0 ? "I" : (_actionType == ActionType.EDIT ? "U" : "D");
                            _rc.RowID = _itemLst.wRid;
                            _rc.wAccountingMiscItemRid = _itemLst.wAccountingMiscItemRid;
                            _rc.wCompNo = _rec.wCompNo;
                            _rc.wYearMth = __curYearMth;
                            _rc.wCurrCode = _itemLst.wCurrCode;
                            _rc.wRollType = _itemLst.wRollType;
                            _rc.wAmt = _itemLst.wAmt;
                            _rc.wStatus = 'A';
                            _rc.wCrtBy = (long)base.UpdateUserRid;
                            _rc.wCrtDt = DateTime.UtcNow.AddHours(8);
                            _rc.wUpdby = (long)base.UpdateUserRid;
                            _rc.wUpdDt = DateTime.UtcNow.AddHours(8);
                            _lst.Add(_rc);
                        }
                    }
                    foreach (MiscRowItemModel _rec in AccountingMiscListBySpecial.ToList()) {
                        foreach (MiscColumnItemModel _itemLst in _rec.ItemList.ToList()) {
                            _rc = new GetAccountingMiscResult();
                            _rc.RecordState = _itemLst.wRid == 0 ? "I" : (_actionType == ActionType.EDIT ? "U" : "D");
                            _rc.RowID = _itemLst.wRid;
                            _rc.wAccountingMiscItemRid = _itemLst.wAccountingMiscItemRid;
                            _rc.wCompNo = _rec.wCompNo;
                            _rc.wYearMth = __curYearMth;
                            _rc.wCurrCode = _itemLst.wCurrCode;
                            _rc.wRollType = _itemLst.wRollType;
                            _rc.wAmt = _itemLst.wAmt;
                            _rc.wStatus = 'A';
                            _rc.wCrtBy = (long)base.UpdateUserRid;
                            _rc.wCrtDt = DateTime.UtcNow.AddHours(8);
                            _rc.wUpdby = (long)base.UpdateUserRid;
                            _rc.wUpdDt = DateTime.UtcNow.AddHours(8);
                            _lst.Add(_rc);
                        }
                    }
                } else {
                    foreach (MiscRowItemModel _rec in AccountingMiscListByGroup.ToList()) {
                        foreach (MiscColumnItemModel _itemLst in _rec.ItemList.ToList()) {
                            _rc = new GetAccountingMiscResult();
                            _rc.RecordState = _itemLst.wRid == 0 ? "I" : (_actionType == ActionType.EDIT ? "U" : "D");
                            _rc.RowID = _itemLst.wRid;
                            _rc.wAccountingMiscItemRid = _itemLst.wAccountingMiscItemRid;
                            _rc.wCompNo = _rec.wCompNo;
                            _rc.wYearMth = __curYearMth;
                            _rc.wCurrCode = _itemLst.wCurrCode;
                            _rc.wRollType = _itemLst.wRollType;
                            _rc.wAmt = _itemLst.wAmt;
                            _rc.wStatus = 'A';
                            _rc.wCrtBy = (long)base.UpdateUserRid;
                            _rc.wCrtDt = DateTime.UtcNow.AddHours(8);
                            _rc.wUpdby = (long)base.UpdateUserRid;
                            _rc.wUpdDt = DateTime.UtcNow.AddHours(8);
                            _lst.Add(_rc);
                        }
                    }
                }
                SetAccountingMiscRt _rt = new SetAccountingMiscRt();
                _rt.pLst = _lst.ToArray();
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bIp = LoginInfo.wCurrentIp;

                SetAccountingMiscRp _rp = __repository.SetAccountingMisc(_rt);
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Accounting Misc. Details", ParamIn.bActionType.ToString(), _rp.msg));
                    return false;
                } else {
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                    }

                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Accounting Misc. Details(Save)", ParamIn.bActionType.ToString(), ex.Message));
                return false;
            }
            return true;
        }


        #endregion
    }
}
