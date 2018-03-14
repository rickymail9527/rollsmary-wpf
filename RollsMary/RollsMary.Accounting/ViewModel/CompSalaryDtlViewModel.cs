using RollsMary.Accounting.AccountingService;
using RollsMary.Accounting.Model;
using RollsMary.Accounting.Service;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Controls;

namespace RollsMary.Accounting.ViewModel {
    public class CompSalaryDtlViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CompSalaryDtlViewModel>(TypeKey);
        }

        #region private properties

        private IAccountingRepository __repository = new AccountingRepository();
        private string __curYearMth = "";
        private string __curLocationGrp = "";
        private string __curLocationGrpName = "";
        private string __showType = "";
        private string __curGrp = "STAFF_SALARY";
        private List<MultipleSelection<string>> __CompNoXMLKeys;
        private List<MultipleSelection<string>> __MiscItemXMLKeys;
        #endregion

        #region Constructor
        public CompSalaryDtlViewModel() {

        }
        #endregion Constructor

        #region public function
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.COMPSALARYDTL;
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
                    if (__curLocationGrp == "mac01") {
                        IsVisLocationMac = Visibility.Visible;
                        LoadMiscTitleMac();
                        LoadDataMac();
                    }
                    else if (__curLocationGrp == "philip02") {
                        IsVisLocationPhp = Visibility.Visible;
                        LoadMiscTitlePHP();
                        LoadDataPHP();
                    }

                    // IsVisGroup = Visibility.Collapsed;

                    LoadSearchPanelData();
                }
                //else {
                //    GetAccountingMiscLstByGrpResult _rc = new GetAccountingMiscLstByGrpResult();
                //    _rc = (GetAccountingMiscLstByGrpResult)ParamIn.bData;
                //    __curLocationGrp = "";
                //    __curLocationGrpName = "";
                //    __curYearMth = _rc.wYearMth;
                //    IsVisLocation = Visibility.Collapsed;
                //    IsVisGroup = Visibility.Visible;
                //    LoadMiscTitle();
                //}

                SetDtlTitleName(Lang.typeCOMPSALARYDTL_Core + ": " + __curLocationGrpName + __curYearMth.Substring(0, 4) + Lang.wYear + __curYearMth.Substring(4, 2) + Lang.wMonth);

                //LoadDataMac();
            }
            IsInitState = false;
            base.Preload();
        }

        public override void Run_ResetCommand() {
            SearchPanelVM?.Reset();
            GetFilterResult(false);

            //LoadMiscTitleMac();
            //LoadDataMac();
            if (__curLocationGrp == "mac01") {
                LoadMiscTitleMac();
                LoadDataMac();
            }
            else if (__curLocationGrp == "philip02") {
                LoadMiscTitlePHP();
                LoadDataPHP();
            }
        }

        public override void Run_SearchCommand() {
            SearchStr = SearchPanelVM.GetSearchStr();
            GetFilterResult(false);
            //LoadMiscTitleMac();
            //LoadDataMac();
            if (__curLocationGrp == "mac01") {
                LoadMiscTitleMac();
                LoadDataMac();
            }
            else if (__curLocationGrp == "philip02") {
                LoadMiscTitlePHP();
                LoadDataPHP();
            }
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
            if (AccountingMiscListMac_Old != null && AccountingMiscListMac != null) {
                foreach (MiscRowItemModel _rc in AccountingMiscListMac_Old.ToList()) {
                    _col = 0;
                    foreach (MiscColumnItemModel _rcDtl in AccountingMiscListMac[_row].ItemList.ToList()) {
                        if (_rcDtl.wAmt != AccountingMiscListMac_Old[_row].ItemList[_col].wAmt) {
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
            //else if (AccountingMiscListBySpecial_Old != null && AccountingMiscListBySpecial != null) {
            //    foreach (MiscRowItemModel _rc in AccountingMiscListBySpecial_Old.ToList()) {
            //        _col = 0;
            //        foreach (MiscColumnItemModel _rcDtl in AccountingMiscListBySpecial[_row].ItemList.ToList()) {
            //            if (_rcDtl.wAmt != AccountingMiscListBySpecial_Old[_row].ItemList[_col].wAmt) {
            //                _changed = true;
            //                break;
            //            }
            //            _col++;
            //        }
            //        if (_changed)
            //            break;
            //        _row++;
            //    }
            //}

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
                    //LoadDataMac();
                    if (__curLocationGrp == "mac01") {
                        LoadMiscTitleMac();
                        LoadDataMac();
                    }
                    else if (__curLocationGrp == "philip02") {
                        LoadMiscTitlePHP();
                        LoadDataPHP();
                    }
                    //else {
                    //    Run_CloseCommand();
                    //}                    
                }
            }
            catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Accounting Misc. Detail", ParamIn.bActionType.ToString(), ex.Message));
            }
            finally {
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

        private Visibility _IsVisLocationMac = Visibility.Collapsed;
        public Visibility IsVisLocationMac {
            get { return _IsVisLocationMac; }
            set {
                Set(() => IsVisLocationMac, ref _IsVisLocationMac, value);
            }
        }

        private Visibility _IsVisLocationPhp = Visibility.Collapsed;
        public Visibility IsVisLocationPhp {
            get { return _IsVisLocationPhp; }
            set {
                Set(() => IsVisLocationPhp, ref _IsVisLocationPhp, value);
            }
        }

        //private Visibility _IsVisGroup = Visibility.Collapsed;
        //public Visibility IsVisGroup {
        //    get { return _IsVisGroup; }
        //    set {
        //        Set(() => IsVisGroup, ref _IsVisGroup, value);
        //    }
        //}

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

        private ObservableCollection<MiscRowItemModel> _AccountingMiscTitleMac;

        public ObservableCollection<MiscRowItemModel> AccountingMiscTitleMac {
            get { return _AccountingMiscTitleMac; }
            set {
                Set(() => AccountingMiscTitleMac, ref _AccountingMiscTitleMac, value);
            }
        }

        private ObservableCollection<MiscRowItemModel> _AccountingMiscTitlePhiPHP;

        public ObservableCollection<MiscRowItemModel> AccountingMiscTitlePhiPHP {
            get { return _AccountingMiscTitlePhiPHP; }
            set {
                Set(() => AccountingMiscTitlePhiPHP, ref _AccountingMiscTitlePhiPHP, value);
            }
        }

        private ObservableCollection<MiscRowItemModel> _AccountingMiscTitlePhiHKD;

        public ObservableCollection<MiscRowItemModel> AccountingMiscTitlePhiHKD {
            get { return _AccountingMiscTitlePhiHKD; }
            set {
                Set(() => AccountingMiscTitlePhiHKD, ref _AccountingMiscTitlePhiHKD, value);
            }
        }

        private ObservableCollection<MiscRowItemModel> _AccountingMiscTitlePhiCNY;

        public ObservableCollection<MiscRowItemModel> AccountingMiscTitlePhiCNY {
            get { return _AccountingMiscTitlePhiCNY; }
            set {
                Set(() => AccountingMiscTitlePhiCNY, ref _AccountingMiscTitlePhiCNY, value);
            }
        }
        //private ObservableCollection<MiscRowItemModel> _AccountingMiscListBySpecial;

        //public ObservableCollection<MiscRowItemModel> AccountingMiscListBySpecial {
        //    get { return _AccountingMiscListBySpecial; }
        //    set {
        //        Set(() => AccountingMiscListBySpecial, ref _AccountingMiscListBySpecial, value);
        //        RaisePropertyChanged("AccountingMiscListBySpecial");
        //    }
        //}

        //private ObservableCollection<MiscRowItemModel> _AccountingMiscListBySpecial_Old;

        //public ObservableCollection<MiscRowItemModel> AccountingMiscListBySpecial_Old {
        //    get { return _AccountingMiscListBySpecial_Old; }
        //    set {
        //        Set(() => AccountingMiscListBySpecial_Old, ref _AccountingMiscListBySpecial_Old, value);
        //        RaisePropertyChanged("AccountingMiscListBySpecial_Old");
        //    }
        //}

        //private ObservableCollection<MiscRowItemModel> _AccountingMiscListByGroup;

        //public ObservableCollection<MiscRowItemModel> AccountingMiscListByGroup {
        //    get { return _AccountingMiscListByGroup; }
        //    set {
        //        Set(() => AccountingMiscListByGroup, ref _AccountingMiscListByGroup, value);
        //        RaisePropertyChanged("AccountingMiscListByGroup");
        //    }
        //}

        //private ObservableCollection<MiscRowItemModel> _AccountingMiscListByGroup_Old;
        //public ObservableCollection<MiscRowItemModel> AccountingMiscListByGroup_Old {
        //    get { return _AccountingMiscListByGroup_Old; }
        //    set {
        //        Set(() => AccountingMiscList_Old, ref _AccountingMiscListByGroup_Old, value);
        //        RaisePropertyChanged("AccountingMiscListByGroup_Old");
        //    }
        //}

        private ObservableCollection<MiscRowItemModel> _AccountingMiscListMac;
        public ObservableCollection<MiscRowItemModel> AccountingMiscListMac {
            get { return _AccountingMiscListMac; }
            set {
                Set(() => AccountingMiscListMac, ref _AccountingMiscListMac, value);
                RaisePropertyChanged("AccountingMiscListMac");
            }
        }

        private ObservableCollection<MiscRowItemModel> _AccountingMiscListMac_Old;
        public ObservableCollection<MiscRowItemModel> AccountingMiscListMac_Old {
            get { return _AccountingMiscListMac_Old; }
            set {
                Set(() => AccountingMiscListMac_Old, ref _AccountingMiscListMac_Old, value);
                RaisePropertyChanged("AccountingMiscListMac_Old");
            }
        }

        private ObservableCollection<MiscRowItemModel> _AccountingMiscListPhiPHP;
        public ObservableCollection<MiscRowItemModel> AccountingMiscListPhiPHP {
            get { return _AccountingMiscListPhiPHP; }
            set {
                Set(() => AccountingMiscListPhiPHP, ref _AccountingMiscListPhiPHP, value);
                RaisePropertyChanged("AccountingMiscListPhiPHP");
            }
        }

        private ObservableCollection<MiscRowItemModel> _AccountingMiscListPhiPHP_Old;
        public ObservableCollection<MiscRowItemModel> AccountingMiscListPhiPHP_Old {
            get { return _AccountingMiscListPhiPHP_Old; }
            set {
                Set(() => AccountingMiscListPhiPHP_Old, ref _AccountingMiscListPhiPHP_Old, value);
                RaisePropertyChanged("AccountingMiscListPhiPHP_Old");
            }
        }

        private ObservableCollection<MiscRowItemModel> _AccountingMiscListPhiHKD;
        public ObservableCollection<MiscRowItemModel> AccountingMiscListPhiHKD {
            get { return _AccountingMiscListPhiHKD; }
            set {
                Set(() => AccountingMiscListPhiHKD, ref _AccountingMiscListPhiHKD, value);
                RaisePropertyChanged("AccountingMiscListPhiHKD");
            }
        }

        private ObservableCollection<MiscRowItemModel> _AccountingMiscListPhiHKD_Old;
        public ObservableCollection<MiscRowItemModel> AccountingMiscListPhiHKD_Old {
            get { return _AccountingMiscListPhiHKD_Old; }
            set {
                Set(() => AccountingMiscListPhiHKD_Old, ref _AccountingMiscListPhiHKD_Old, value);
                RaisePropertyChanged("AccountingMiscListPhiHKD_Old");
            }
        }

        private ObservableCollection<MiscRowItemModel> _AccountingMiscListPhiCNY;
        public ObservableCollection<MiscRowItemModel> AccountingMiscListPhiCNY {
            get { return _AccountingMiscListPhiCNY; }
            set {
                Set(() => AccountingMiscListPhiCNY, ref _AccountingMiscListPhiCNY, value);
                RaisePropertyChanged("AccountingMiscListPhiCNY");
            }
        }

        private ObservableCollection<MiscRowItemModel> _AccountingMiscListPhiCNY_Old;
        public ObservableCollection<MiscRowItemModel> AccountingMiscListPhiCNY_Old {
            get { return _AccountingMiscListPhiCNY_Old; }
            set {
                Set(() => AccountingMiscListPhiCNY_Old, ref _AccountingMiscListPhiCNY_Old, value);
                RaisePropertyChanged("AccountingMiscListPhiCNY_Old");
            }
        }
        #endregion

        #region private function

        private void LoadMiscTitleMac() {
            GetAccountingMiscItemRp _u = __repository.GetAccountingMiscItem(new GetAccountingMiscItemRt { pGroup = __curGrp, pLocationGrp = __curLocationGrp, pYearMth = __curYearMth, pStatus = 'A' });
            if (_u.wRecordCount > 0 && _u.msg == "OK") {
                AccountingMiscTitleMac = new ObservableCollection<MiscRowItemModel>();
                MiscItemLst = new ObservableCollection<GetAccountingMiscItemResult>(_u.wLst);
                ObservableCollection<MiscColumnItemModel> _titleColumns = new ObservableCollection<MiscColumnItemModel>();
                //foreach (var item in MiscItemLst.Where(q => q.wType == "MISC").OrderBy(s => s.wSeqNo)) {
                foreach (var item in MiscItemLst.OrderBy(s => s.wSeqNo)) {
                    if (__MiscItemXMLKeys != null && __MiscItemXMLKeys.Count > 0) {
                        if (__MiscItemXMLKeys.Where(q => q.SelectionItem == item.RowID.ToString()).Any()) {
                            _titleColumns.Add(new MiscColumnItemModel() { wCompNo = 0, wAccountingMiscItemRid = 0, wItemCName = item.wItemCName, wAmt = 0 });
                        }
                    }
                    else {
                        _titleColumns.Add(new MiscColumnItemModel() { wCompNo = 0, wAccountingMiscItemRid = 0, wItemCName = item.wItemCName, wAmt = 0 });
                    }
                }
                AccountingMiscTitleMac.Add(new MiscRowItemModel() { wCompNo = 0, wCompName = "", ItemList = _titleColumns });
            }
        }

        private void LoadMiscTitlePHP() {
            GetAccountingMiscItemRp _u = __repository.GetAccountingMiscItem(new GetAccountingMiscItemRt { pGroup = __curGrp, pLocationGrp = __curLocationGrp, pYearMth = __curYearMth, pStatus = 'A' });
            if (_u.wRecordCount > 0 && _u.msg == "OK") {
                MiscItemLst = new ObservableCollection<GetAccountingMiscItemResult>(_u.wLst);

                AccountingMiscTitlePhiPHP = new ObservableCollection<MiscRowItemModel>();
                ObservableCollection<MiscColumnItemModel> _titleColumnsPHP = new ObservableCollection<MiscColumnItemModel>();

                AccountingMiscTitlePhiHKD = new ObservableCollection<MiscRowItemModel>();
                ObservableCollection<MiscColumnItemModel> _titleColumnsHKD = new ObservableCollection<MiscColumnItemModel>();

                AccountingMiscTitlePhiCNY = new ObservableCollection<MiscRowItemModel>();
                ObservableCollection<MiscColumnItemModel> _titleColumnsCNY = new ObservableCollection<MiscColumnItemModel>();

                //foreach (var item in MiscItemLst.Where(q => q.wType == "MISC").OrderBy(s => s.wSeqNo)) {
                foreach (var item in MiscItemLst.Where(s => s.wItemCd == "STAFF_MONTH_SALARY" || s.wItemCd == "STAFFSALARY_PHILSUN" || s.wItemCd == "STAFFSALARY_CAGAYAN").OrderBy(s => s.wSeqNo)) {
                    if (__MiscItemXMLKeys != null && __MiscItemXMLKeys.Count > 0) {
                        if (__MiscItemXMLKeys.Where(q => q.SelectionItem == item.RowID.ToString()).Any()) {
                            _titleColumnsPHP.Add(new MiscColumnItemModel() { wCompNo = 0, wAccountingMiscItemRid = 0, wItemCName = item.wItemCName, wAmt = 0 });
                        }
                    }
                    else {
                        _titleColumnsPHP.Add(new MiscColumnItemModel() { wCompNo = 0, wAccountingMiscItemRid = 0, wItemCName = item.wItemCName, wAmt = 0 });
                    }
                }
                AccountingMiscTitlePhiPHP.Add(new MiscRowItemModel() { wCompNo = 0, wCompName = "", ItemList = _titleColumnsPHP });


                foreach (var item in MiscItemLst.Where(s => s.wItemCd == "STAFFWAGE1" || s.wItemCd == "STAFFWAGE2" || s.wItemCd == "STAFFSALARY_MARKETING" || s.wItemCd == "STAFFSALARY_CAGAYAN").OrderBy(s => s.wSeqNo)) {
                    if (__MiscItemXMLKeys != null && __MiscItemXMLKeys.Count > 0) {
                        if (__MiscItemXMLKeys.Where(q => q.SelectionItem == item.RowID.ToString()).Any()) {
                            _titleColumnsHKD.Add(new MiscColumnItemModel() { wCompNo = 0, wAccountingMiscItemRid = 0, wItemCName = item.wItemCName, wAmt = 0 });
                        }
                    }
                    else {
                        _titleColumnsHKD.Add(new MiscColumnItemModel() { wCompNo = 0, wAccountingMiscItemRid = 0, wItemCName = item.wItemCName, wAmt = 0 });
                    }
                }
                AccountingMiscTitlePhiHKD.Add(new MiscRowItemModel() { wCompNo = 0, wCompName = "", ItemList = _titleColumnsHKD });

                foreach (var item in MiscItemLst.Where(s => s.wItemCd == "STAFFWAGE2").OrderBy(s => s.wSeqNo)) {
                    if (__MiscItemXMLKeys != null && __MiscItemXMLKeys.Count > 0) {
                        if (__MiscItemXMLKeys.Where(q => q.SelectionItem == item.RowID.ToString()).Any()) {
                            _titleColumnsCNY.Add(new MiscColumnItemModel() { wCompNo = 0, wAccountingMiscItemRid = 0, wItemCName = item.wItemCName, wAmt = 0 });
                        }
                    }
                    else {
                        _titleColumnsCNY.Add(new MiscColumnItemModel() { wCompNo = 0, wAccountingMiscItemRid = 0, wItemCName = item.wItemCName, wAmt = 0 });
                    }
                }
                AccountingMiscTitlePhiCNY.Add(new MiscRowItemModel() { wCompNo = 0, wCompName = "", ItemList = _titleColumnsCNY });
            }
        }
        private void LoadSearchPanelData() {
            SearchCompanyLst = new List<Option>();
            SearchMiscItemLst = new List<Option>();
            GetAccountingMiscRp _u = __repository.GetAccountingMisc(new GetAccountingMiscRt { pGroup = __curGrp, pLocationGrp = __curLocationGrp, pYearMth = __curYearMth, pStatus = 'A', pIsReport = 'N' });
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
                //foreach (var item in MiscItemLst.Where(q => q.wType == "MISC").OrderBy(s => s.wSeqNo)) {
                foreach (var item in MiscItemLst.OrderBy(s => s.wSeqNo)) {
                    SearchMiscItemLst.Add(new Option() { Key = item.RowID.ToString(), Title = item.wItemCName });
                }
            }
            _spvm.UcList2VM.ItemList = SearchMiscItemLst;
        }

        private void LoadDataMac() {
            IsBusy = true;
            try {

                GetAccountingMiscRp _u = __repository.GetAccountingMisc(new GetAccountingMiscRt { pGroup = __curGrp, pLocationGrp = __curLocationGrp, pYearMth = __curYearMth, pStatus = 'A', pIsReport = 'N' });
                if (_u.wRecordCount > 0 && _u.msg == "OK") {

                    AccountingMiscListMac = new ObservableCollection<MiscRowItemModel>();


                    List<GetAccountingMiscResult> _miscLst = new List<GetAccountingMiscResult>();
                    if (__CompNoXMLKeys != null && __CompNoXMLKeys.Count > 0) {
                        foreach (GetAccountingMiscResult _rc in _u.wLst.Where(q => q.wCompNo > 0).ToList()) {
                            if (__CompNoXMLKeys.Where(q => q.SelectionItem == _rc.wCompNo.ToString()).Any()) {
                                _miscLst.Add(_rc);
                            }
                        }
                    }
                    else {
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
                            //foreach (var item in MiscItemLst.Where(q => q.wType == "MISC").OrderBy(s => s.wSeqNo)) {
                            foreach (var item in MiscItemLst.OrderBy(s => s.wSeqNo)) {
                                decimal _value = 0;
                                long _rid = 0;
                                if (__MiscItemXMLKeys != null && __MiscItemXMLKeys.Count > 0) {
                                    if (__MiscItemXMLKeys.Where(q => q.SelectionItem == item.RowID.ToString()).Any()) {
                                        _value = _miscLst.Where(q => q.wCompNo == _row.wCompNo && q.wAccountingMiscItemRid == item.RowID && q.wCurrCode == _row.wCurrCode && q.wRollType == _row.wRollType).Select(s => s.wAmt).FirstOrDefault();
                                        _rid = _miscLst.Where(q => q.wCompNo == _row.wCompNo && q.wAccountingMiscItemRid == item.RowID && q.wCurrCode == _row.wCurrCode && q.wRollType == _row.wRollType).Select(s => s.RowID).FirstOrDefault();
                                        //      _strFormat = item.wItemCd.Contains("FXRATE") ? Share.Global.Constants.ConstantString.STR_RATE_FORMAT : Share.Global.Constants.ConstantString.STR_AMT_FORMAT_PART_NOPOINT;
                                        _titleColumns.Add(new MiscColumnItemModel() { wRid = _rid, wCompNo = _row.wCompNo, wAccountingMiscItemRid = item.RowID, wItemCName = "", wCurrCode = _row.wCurrCode, wRollType = _row.wRollType, wAmt = _value });
                                    }
                                }
                                else {
                                    _value = _miscLst.Where(q => q.wCompNo == _row.wCompNo && q.wAccountingMiscItemRid == item.RowID && q.wCurrCode == _row.wCurrCode && q.wRollType == _row.wRollType).Select(s => s.wAmt).FirstOrDefault();
                                    _rid = _miscLst.Where(q => q.wCompNo == _row.wCompNo && q.wAccountingMiscItemRid == item.RowID && q.wCurrCode == _row.wCurrCode && q.wRollType == _row.wRollType).Select(s => s.RowID).FirstOrDefault();
                                    //    _strFormat = item.wItemCd.Contains("FXRATE") ? Share.Global.Constants.ConstantString.STR_RATE_FORMAT : Share.Global.Constants.ConstantString.STR_AMT_FORMAT_PART_NOPOINT;
                                    _titleColumns.Add(new MiscColumnItemModel() { wRid = _rid, wCompNo = _row.wCompNo, wAccountingMiscItemRid = item.RowID, wItemCName = "", wCurrCode = _row.wCurrCode, wRollType = _row.wRollType, wAmt = _value });
                                }

                            }
                            AccountingMiscListMac.Add(new MiscRowItemModel() { wCompNo = _row.wCompNo, wCurrCode = _row.wCurrCode, wCompName = _row.wCompName, ItemList = _titleColumns });
                        }

                        //// 客人數/員工數                             
                        //AccountingMiscListBySpecial = new ObservableCollection<MiscRowItemModel>();
                        //foreach (var item in MiscItemLst.Where(q => q.wType == "EXPENSEBAG").OrderBy(s => s.wSeqNo)) {
                        //    ObservableCollection<MiscColumnItemModel> _titleColumns = new ObservableCollection<MiscColumnItemModel>();
                        //    decimal _value = 0;
                        //    long _rid = 0;
                        //    if (_u.wLst.Where(q => q.wAccountingMiscItemRid == item.RowID).Any()) {
                        //        _value = _u.wLst.Where(q => q.wAccountingMiscItemRid == item.RowID).Select(s => s.wAmt).FirstOrDefault();
                        //        _rid = _u.wLst.Where(q => q.wAccountingMiscItemRid == item.RowID).Select(s => s.RowID).FirstOrDefault();
                        //        //  _strFormat = Share.Global.Constants.ConstantString.STR_AMT_FORMAT_PART_NOPOINT;
                        //        _titleColumns.Add(new MiscColumnItemModel() { wRid = _rid, wCompNo = 0, wAccountingMiscItemRid = item.RowID, wItemCName = "", wCurrCode = "HKD", wRollType = "", wAmt = _value });
                        //    }
                        //    AccountingMiscListBySpecial.Add(new MiscRowItemModel() { wCompNo = 0, wCurrCode = "HKD", wCompName = item.wItemCName, ItemList = _titleColumns });
                        //}

                    }
                    //else {
                    //    // 已扣過期M(歸股東) / 扣過期M(歸公司)  ........
                    //    AccountingMiscListByGroup = new ObservableCollection<MiscRowItemModel>();
                    //    foreach (var item in MiscItemLst.Where(q => q.wLocationGrp == "").OrderBy(s => s.wSeqNo)) {
                    //        ObservableCollection<MiscColumnItemModel> _titleColumns = new ObservableCollection<MiscColumnItemModel>();
                    //        decimal _value = 0;
                    //        long _rid = 0;
                    //        if (_u.wLst.Where(q => q.wAccountingMiscItemRid == item.RowID).Any()) {
                    //            _value = _u.wLst.Where(q => q.wAccountingMiscItemRid == item.RowID).Select(s => s.wAmt).FirstOrDefault();
                    //            _rid = _u.wLst.Where(q => q.wAccountingMiscItemRid == item.RowID).Select(s => s.RowID).FirstOrDefault();
                    //            //  _strFormat = Share.Global.Constants.ConstantString.STR_AMT_FORMAT_PART_NOPOINT;
                    //            _titleColumns.Add(new MiscColumnItemModel() { wRid = _rid, wCompNo = 0, wAccountingMiscItemRid = item.RowID, wItemCName = "", wCurrCode = "HKD", wRollType = "", wAmt = _value });
                    //        }
                    //        AccountingMiscListByGroup.Add(new MiscRowItemModel() { wCompNo = 0, wCurrCode = "HKD", wCompName = item.wItemCName, ItemList = _titleColumns });
                    //    }
                    //}
                }

            }
            catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Accounting Misc. Details(Load)", ParamIn.bActionType.ToString(), ex.Message));
                IsBusy = false;
            }
            finally {
                IsBusy = false;
                AccountingMiscListMac_Old = new ObservableCollection<MiscRowItemModel>();
                //AccountingMiscListBySpecial_Old = new ObservableCollection<MiscRowItemModel>();
                //AccountingMiscListByGroup_Old = new ObservableCollection<MiscRowItemModel>();
                if (__showType == "LOCATION") {
                    foreach (var _rc in AccountingMiscListMac) {
                        MiscRowItemModel _rec = new MiscRowItemModel();
                        MiscColumnItemModel _recDtl = new MiscColumnItemModel();
                        _rec = (MiscRowItemModel)Utils.CloneObject(_rc);
                        ObservableCollection<MiscColumnItemModel> _titleColumns = new ObservableCollection<MiscColumnItemModel>();
                        foreach (var _dtl in _rc.ItemList) {
                            _recDtl = (MiscColumnItemModel)Utils.CloneObject(_dtl);
                            _titleColumns.Add(_recDtl);
                        }
                        _rec.ItemList = _titleColumns;
                        AccountingMiscListMac_Old.Add(_rec);
                    }
                    //foreach (var _rc in AccountingMiscListBySpecial) {
                    //    MiscRowItemModel _rec = new MiscRowItemModel();
                    //    MiscColumnItemModel _recDtl = new MiscColumnItemModel();
                    //    _rec = (MiscRowItemModel)Utils.CloneObject(_rc);
                    //    ObservableCollection<MiscColumnItemModel> _titleColumns = new ObservableCollection<MiscColumnItemModel>();
                    //    foreach (var _dtl in _rc.ItemList) {
                    //        _recDtl = (MiscColumnItemModel)Utils.CloneObject(_dtl);
                    //        _titleColumns.Add(_recDtl);
                    //    }
                    //    _rec.ItemList = _titleColumns;
                    //    AccountingMiscListBySpecial_Old.Add(_rec);
                    //}
                }
                //else {
                //    foreach (var _rc in AccountingMiscListByGroup) {
                //        MiscRowItemModel _rec = new MiscRowItemModel();
                //        MiscColumnItemModel _recDtl = new MiscColumnItemModel();
                //        _rec = (MiscRowItemModel)Utils.CloneObject(_rc);
                //        ObservableCollection<MiscColumnItemModel> _titleColumns = new ObservableCollection<MiscColumnItemModel>();
                //        foreach (var _dtl in _rc.ItemList) {
                //            _recDtl = (MiscColumnItemModel)Utils.CloneObject(_dtl);
                //            _titleColumns.Add(_recDtl);
                //        }
                //        _rec.ItemList = _titleColumns;
                //        AccountingMiscListByGroup_Old.Add(_rec);
                //    }
                //}
            }
            //UpdateRefNum();

        }

        private void LoadDataPHP() {
            IsBusy = true;
            try {

                GetAccountingMiscRp _u = __repository.GetAccountingMisc(new GetAccountingMiscRt { pGroup = __curGrp, pLocationGrp = __curLocationGrp, pYearMth = __curYearMth, pStatus = 'A', pIsReport = 'N' });
                if (_u.wRecordCount > 0 && _u.msg == "OK") {

                    AccountingMiscListPhiPHP = new ObservableCollection<MiscRowItemModel>();
                    AccountingMiscListPhiHKD = new ObservableCollection<MiscRowItemModel>();
                    AccountingMiscListPhiCNY = new ObservableCollection<MiscRowItemModel>();

                    List<GetAccountingMiscResult> _miscLstPHP = new List<GetAccountingMiscResult>();
                    List<GetAccountingMiscResult> _miscLstHKD = new List<GetAccountingMiscResult>();
                    List<GetAccountingMiscResult> _miscLstCNY = new List<GetAccountingMiscResult>();

                    if (__CompNoXMLKeys != null && __CompNoXMLKeys.Count > 0) {
                        //foreach (GetAccountingMiscResult _rc in _u.wLst.Where(q => q.wCompNo > 0 ).ToList()) {
                        foreach (GetAccountingMiscResult _rc in _u.wLst.Where(q => q.wCurrCode == "PHP" && q.wCompNo > 0).ToList()) {
                            if (__CompNoXMLKeys.Where(q => q.SelectionItem == _rc.wCompNo.ToString()).Any()) {
                                _miscLstPHP.Add(_rc);
                            }
                        }

                        foreach (GetAccountingMiscResult _rc in _u.wLst.Where(q => q.wCurrCode == "HKD" && q.wCompNo > 0).ToList()) {
                            if (__CompNoXMLKeys.Where(q => q.SelectionItem == _rc.wCompNo.ToString()).Any()) {
                                _miscLstHKD.Add(_rc);
                            }
                        }
                        foreach (GetAccountingMiscResult _rc in _u.wLst.Where(q => q.wCurrCode == "CNY" && q.wCompNo > 0).ToList()) {
                            if (__CompNoXMLKeys.Where(q => q.SelectionItem == _rc.wCompNo.ToString()).Any()) {
                                _miscLstHKD.Add(_rc);
                            }
                        }
                    }
                    else {
                        _miscLstPHP = _u.wLst.Where(q => q.wCurrCode == "PHP" && q.wCompNo > 0).ToList();
                        _miscLstHKD = _u.wLst.Where(q => q.wCurrCode == "HKD" && q.wCompNo > 0).ToList();
                        _miscLstCNY = _u.wLst.Where(q => q.wCurrCode == "CNY" && q.wCompNo > 0).ToList();
                    }


                    var _grpLstPHP = _miscLstPHP.GroupBy(x => new { x.wCompNo, x.wCompName, x.wCurrCode, x.wRollType, x.wSortSeq })
                               .Select(cl => new {
                                   wCompNo = cl.First().wCompNo,
                                   wCompName = cl.First().wCompName,
                                   wCurrCode = cl.First().wCurrCode,
                                   wRollType = cl.First().wRollType,
                                   wSortSeq = cl.First().wSortSeq
                               }).ToList();

                    var _grpLstHKD = _miscLstHKD.GroupBy(x => new { x.wCompNo, x.wCompName, x.wCurrCode, x.wRollType, x.wSortSeq })
                               .Select(cl => new {
                                   wCompNo = cl.First().wCompNo,
                                   wCompName = cl.First().wCompName,
                                   wCurrCode = cl.First().wCurrCode,
                                   wRollType = cl.First().wRollType,
                                   wSortSeq = cl.First().wSortSeq
                               }).ToList();

                    var _grpLstCNY = _miscLstCNY.GroupBy(x => new { x.wCompNo, x.wCompName, x.wCurrCode, x.wRollType, x.wSortSeq })
                               .Select(cl => new {
                                   wCompNo = cl.First().wCompNo,
                                   wCompName = cl.First().wCompName,
                                   wCurrCode = cl.First().wCurrCode,
                                   wRollType = cl.First().wRollType,
                                   wSortSeq = cl.First().wSortSeq
                               }).ToList();

                    //string _strFormat = "";
                    if (__showType == "LOCATION") {
                        foreach (var _row in _grpLstPHP.OrderBy(s => s.wSortSeq).ThenBy(t => t.wCurrCode)) {
                            ObservableCollection<MiscColumnItemModel> _titleColumns = new ObservableCollection<MiscColumnItemModel>();
                            //foreach (var item in MiscItemLst.Where(q => q.wType == "MISC").OrderBy(s => s.wSeqNo)) {
                            foreach (var item in MiscItemLst.Where(s => s.wItemCd == "STAFF_MONTH_SALARY" || s.wItemCd == "STAFFSALARY_PHILSUN" || s.wItemCd == "STAFFSALARY_CAGAYAN").OrderBy(s => s.wSeqNo)) {
                                decimal _value = 0;
                                long _rid = 0;
                                if (__MiscItemXMLKeys != null && __MiscItemXMLKeys.Count > 0) {
                                    if (__MiscItemXMLKeys.Where(q => q.SelectionItem == item.RowID.ToString()).Any()) {
                                        _value = _miscLstPHP.Where(q => q.wCompNo == _row.wCompNo && q.wAccountingMiscItemRid == item.RowID && q.wCurrCode == _row.wCurrCode && q.wRollType == _row.wRollType).Select(s => s.wAmt).FirstOrDefault();
                                        _rid = _miscLstPHP.Where(q => q.wCompNo == _row.wCompNo && q.wAccountingMiscItemRid == item.RowID && q.wCurrCode == _row.wCurrCode && q.wRollType == _row.wRollType).Select(s => s.RowID).FirstOrDefault();
                                        //      _strFormat = item.wItemCd.Contains("FXRATE") ? Share.Global.Constants.ConstantString.STR_RATE_FORMAT : Share.Global.Constants.ConstantString.STR_AMT_FORMAT_PART_NOPOINT;
                                        _titleColumns.Add(new MiscColumnItemModel() { wRid = _rid, wCompNo = _row.wCompNo, wAccountingMiscItemRid = item.RowID, wItemCName = "", wCurrCode = _row.wCurrCode, wRollType = _row.wRollType, wAmt = _value });
                                    }
                                }
                                else {
                                    _value = _miscLstPHP.Where(q => q.wCompNo == _row.wCompNo && q.wAccountingMiscItemRid == item.RowID && q.wCurrCode == _row.wCurrCode && q.wRollType == _row.wRollType).Select(s => s.wAmt).FirstOrDefault();
                                    _rid = _miscLstPHP.Where(q => q.wCompNo == _row.wCompNo && q.wAccountingMiscItemRid == item.RowID && q.wCurrCode == _row.wCurrCode && q.wRollType == _row.wRollType).Select(s => s.RowID).FirstOrDefault();
                                    //    _strFormat = item.wItemCd.Contains("FXRATE") ? Share.Global.Constants.ConstantString.STR_RATE_FORMAT : Share.Global.Constants.ConstantString.STR_AMT_FORMAT_PART_NOPOINT;
                                    _titleColumns.Add(new MiscColumnItemModel() { wRid = _rid, wCompNo = _row.wCompNo, wAccountingMiscItemRid = item.RowID, wItemCName = "", wCurrCode = _row.wCurrCode, wRollType = _row.wRollType, wAmt = _value });
                                }

                            }
                            AccountingMiscListPhiPHP.Add(new MiscRowItemModel() { wCompNo = _row.wCompNo, wCurrCode = _row.wCurrCode, wCompName = _row.wCompName, ItemList = _titleColumns });
                        }

                        foreach (var _row in _grpLstHKD.OrderBy(s => s.wSortSeq).ThenBy(t => t.wCurrCode)) {
                            ObservableCollection<MiscColumnItemModel> _titleColumns = new ObservableCollection<MiscColumnItemModel>();
                            //foreach (var item in MiscItemLst.Where(q => q.wType == "MISC").OrderBy(s => s.wSeqNo)) {
                            foreach (var item in MiscItemLst.Where(s => s.wItemCd == "STAFFWAGE1" || s.wItemCd == "STAFFWAGE2" || s.wItemCd == "STAFFSALARY_MARKETING" || s.wItemCd == "STAFFSALARY_CAGAYAN").OrderBy(s => s.wSeqNo)) {
                                decimal _value = 0;
                                long _rid = 0;
                                if (__MiscItemXMLKeys != null && __MiscItemXMLKeys.Count > 0) {
                                    if (__MiscItemXMLKeys.Where(q => q.SelectionItem == item.RowID.ToString()).Any()) {
                                        _value = _miscLstHKD.Where(q => q.wCompNo == _row.wCompNo && q.wAccountingMiscItemRid == item.RowID && q.wCurrCode == _row.wCurrCode && q.wRollType == _row.wRollType).Select(s => s.wAmt).FirstOrDefault();
                                        _rid = _miscLstHKD.Where(q => q.wCompNo == _row.wCompNo && q.wAccountingMiscItemRid == item.RowID && q.wCurrCode == _row.wCurrCode && q.wRollType == _row.wRollType).Select(s => s.RowID).FirstOrDefault();
                                        //      _strFormat = item.wItemCd.Contains("FXRATE") ? Share.Global.Constants.ConstantString.STR_RATE_FORMAT : Share.Global.Constants.ConstantString.STR_AMT_FORMAT_PART_NOPOINT;
                                        _titleColumns.Add(new MiscColumnItemModel() { wRid = _rid, wCompNo = _row.wCompNo, wAccountingMiscItemRid = item.RowID, wItemCName = "", wCurrCode = _row.wCurrCode, wRollType = _row.wRollType, wAmt = _value });
                                    }
                                }
                                else {
                                    _value = _miscLstHKD.Where(q => q.wCompNo == _row.wCompNo && q.wAccountingMiscItemRid == item.RowID && q.wCurrCode == _row.wCurrCode && q.wRollType == _row.wRollType).Select(s => s.wAmt).FirstOrDefault();
                                    _rid = _miscLstHKD.Where(q => q.wCompNo == _row.wCompNo && q.wAccountingMiscItemRid == item.RowID && q.wCurrCode == _row.wCurrCode && q.wRollType == _row.wRollType).Select(s => s.RowID).FirstOrDefault();
                                    //    _strFormat = item.wItemCd.Contains("FXRATE") ? Share.Global.Constants.ConstantString.STR_RATE_FORMAT : Share.Global.Constants.ConstantString.STR_AMT_FORMAT_PART_NOPOINT;
                                    _titleColumns.Add(new MiscColumnItemModel() { wRid = _rid, wCompNo = _row.wCompNo, wAccountingMiscItemRid = item.RowID, wItemCName = "", wCurrCode = _row.wCurrCode, wRollType = _row.wRollType, wAmt = _value });
                                }

                            }
                            AccountingMiscListPhiHKD.Add(new MiscRowItemModel() { wCompNo = _row.wCompNo, wCurrCode = _row.wCurrCode, wCompName = _row.wCompName, ItemList = _titleColumns });
                        }

                        foreach (var _row in _grpLstCNY.OrderBy(s => s.wSortSeq).ThenBy(t => t.wCurrCode)) {
                            ObservableCollection<MiscColumnItemModel> _titleColumns = new ObservableCollection<MiscColumnItemModel>();
                            //foreach (var item in MiscItemLst.Where(q => q.wType == "MISC").OrderBy(s => s.wSeqNo)) {
                            foreach (var item in MiscItemLst.Where(s => s.wItemCd == "STAFFWAGE2").OrderBy(s => s.wSeqNo)) {
                                decimal _value = 0;
                                long _rid = 0;
                                if (__MiscItemXMLKeys != null && __MiscItemXMLKeys.Count > 0) {
                                    if (__MiscItemXMLKeys.Where(q => q.SelectionItem == item.RowID.ToString()).Any()) {
                                        _value = _miscLstCNY.Where(q => q.wCompNo == _row.wCompNo && q.wAccountingMiscItemRid == item.RowID && q.wCurrCode == _row.wCurrCode && q.wRollType == _row.wRollType).Select(s => s.wAmt).FirstOrDefault();
                                        _rid = _miscLstCNY.Where(q => q.wCompNo == _row.wCompNo && q.wAccountingMiscItemRid == item.RowID && q.wCurrCode == _row.wCurrCode && q.wRollType == _row.wRollType).Select(s => s.RowID).FirstOrDefault();
                                        //      _strFormat = item.wItemCd.Contains("FXRATE") ? Share.Global.Constants.ConstantString.STR_RATE_FORMAT : Share.Global.Constants.ConstantString.STR_AMT_FORMAT_PART_NOPOINT;
                                        _titleColumns.Add(new MiscColumnItemModel() { wRid = _rid, wCompNo = _row.wCompNo, wAccountingMiscItemRid = item.RowID, wItemCName = "", wCurrCode = _row.wCurrCode, wRollType = _row.wRollType, wAmt = _value });
                                    }
                                }
                                else {
                                    _value = _miscLstCNY.Where(q => q.wCompNo == _row.wCompNo && q.wAccountingMiscItemRid == item.RowID && q.wCurrCode == _row.wCurrCode && q.wRollType == _row.wRollType).Select(s => s.wAmt).FirstOrDefault();
                                    _rid = _miscLstCNY.Where(q => q.wCompNo == _row.wCompNo && q.wAccountingMiscItemRid == item.RowID && q.wCurrCode == _row.wCurrCode && q.wRollType == _row.wRollType).Select(s => s.RowID).FirstOrDefault();
                                    //    _strFormat = item.wItemCd.Contains("FXRATE") ? Share.Global.Constants.ConstantString.STR_RATE_FORMAT : Share.Global.Constants.ConstantString.STR_AMT_FORMAT_PART_NOPOINT;
                                    _titleColumns.Add(new MiscColumnItemModel() { wRid = _rid, wCompNo = _row.wCompNo, wAccountingMiscItemRid = item.RowID, wItemCName = "", wCurrCode = _row.wCurrCode, wRollType = _row.wRollType, wAmt = _value });
                                }

                            }
                            AccountingMiscListPhiCNY.Add(new MiscRowItemModel() { wCompNo = _row.wCompNo, wCurrCode = _row.wCurrCode, wCompName = _row.wCompName, ItemList = _titleColumns });
                        }
                    }
                }

            }
            catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Accounting Misc. Details(Load)", ParamIn.bActionType.ToString(), ex.Message));
                IsBusy = false;
            }
            finally {
                IsBusy = false;
                AccountingMiscListPhiPHP_Old = new ObservableCollection<MiscRowItemModel>();
                AccountingMiscListPhiHKD_Old = new ObservableCollection<MiscRowItemModel>();
                AccountingMiscListPhiCNY_Old = new ObservableCollection<MiscRowItemModel>();
                //AccountingMiscListBySpecial_Old = new ObservableCollection<MiscRowItemModel>();
                //AccountingMiscListByGroup_Old = new ObservableCollection<MiscRowItemModel>();
                if (__showType == "LOCATION") {
                    foreach (var _rc in AccountingMiscListPhiPHP) {
                        MiscRowItemModel _rec = new MiscRowItemModel();
                        MiscColumnItemModel _recDtl = new MiscColumnItemModel();
                        _rec = (MiscRowItemModel)Utils.CloneObject(_rc);
                        ObservableCollection<MiscColumnItemModel> _titleColumns = new ObservableCollection<MiscColumnItemModel>();
                        foreach (var _dtl in _rc.ItemList) {
                            _recDtl = (MiscColumnItemModel)Utils.CloneObject(_dtl);
                            _titleColumns.Add(_recDtl);
                        }
                        _rec.ItemList = _titleColumns;
                        AccountingMiscListPhiPHP_Old.Add(_rec);
                    }

                    foreach (var _rc in AccountingMiscListPhiHKD) {
                        MiscRowItemModel _rec = new MiscRowItemModel();
                        MiscColumnItemModel _recDtl = new MiscColumnItemModel();
                        _rec = (MiscRowItemModel)Utils.CloneObject(_rc);
                        ObservableCollection<MiscColumnItemModel> _titleColumns = new ObservableCollection<MiscColumnItemModel>();
                        foreach (var _dtl in _rc.ItemList) {
                            _recDtl = (MiscColumnItemModel)Utils.CloneObject(_dtl);
                            _titleColumns.Add(_recDtl);
                        }
                        _rec.ItemList = _titleColumns;
                        AccountingMiscListPhiHKD_Old.Add(_rec);
                    }

                    foreach (var _rc in AccountingMiscListPhiCNY) {
                        MiscRowItemModel _rec = new MiscRowItemModel();
                        MiscColumnItemModel _recDtl = new MiscColumnItemModel();
                        _rec = (MiscRowItemModel)Utils.CloneObject(_rc);
                        ObservableCollection<MiscColumnItemModel> _titleColumns = new ObservableCollection<MiscColumnItemModel>();
                        foreach (var _dtl in _rc.ItemList) {
                            _recDtl = (MiscColumnItemModel)Utils.CloneObject(_dtl);
                            _titleColumns.Add(_recDtl);
                        }
                        _rec.ItemList = _titleColumns;
                        AccountingMiscListPhiCNY_Old.Add(_rec);
                    }
                    //foreach (var _rc in AccountingMiscListBySpecial) {
                    //    MiscRowItemModel _rec = new MiscRowItemModel();
                    //    MiscColumnItemModel _recDtl = new MiscColumnItemModel();
                    //    _rec = (MiscRowItemModel)Utils.CloneObject(_rc);
                    //    ObservableCollection<MiscColumnItemModel> _titleColumns = new ObservableCollection<MiscColumnItemModel>();
                    //    foreach (var _dtl in _rc.ItemList) {
                    //        _recDtl = (MiscColumnItemModel)Utils.CloneObject(_dtl);
                    //        _titleColumns.Add(_recDtl);
                    //    }
                    //    _rec.ItemList = _titleColumns;
                    //    AccountingMiscListBySpecial_Old.Add(_rec);
                    //}
                }
                //else {
                //    foreach (var _rc in AccountingMiscListByGroup) {
                //        MiscRowItemModel _rec = new MiscRowItemModel();
                //        MiscColumnItemModel _recDtl = new MiscColumnItemModel();
                //        _rec = (MiscRowItemModel)Utils.CloneObject(_rc);
                //        ObservableCollection<MiscColumnItemModel> _titleColumns = new ObservableCollection<MiscColumnItemModel>();
                //        foreach (var _dtl in _rc.ItemList) {
                //            _recDtl = (MiscColumnItemModel)Utils.CloneObject(_dtl);
                //            _titleColumns.Add(_recDtl);
                //        }
                //        _rec.ItemList = _titleColumns;
                //        AccountingMiscListByGroup_Old.Add(_rec);
                //    }
                //}
            }
            //UpdateRefNum();

        }

        private bool SaveData(ActionType _actionType) {

            try {
                List<GetAccountingMiscResult> _lst = new List<GetAccountingMiscResult>();
                GetAccountingMiscResult _rc = new GetAccountingMiscResult();
                if (__showType == "LOCATION") {

                    if (__curLocationGrp == "mac01") {
                        foreach (MiscRowItemModel _rec in AccountingMiscListMac.ToList()) {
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
                    else if (__curLocationGrp == "philip02") {
                        foreach (MiscRowItemModel _rec in AccountingMiscListPhiPHP.ToList()) {
                            foreach (MiscColumnItemModel _itemLst in _rec.ItemList.ToList()) {
                                _rc = new GetAccountingMiscResult();
                                _rc.RecordState = _itemLst.wRid == 0 ? "I" : (_actionType == ActionType.EDIT ? "U" : "D");
                                _rc.RowID = _itemLst.wRid;
                                _rc.wAccountingMiscItemRid = _itemLst.wAccountingMiscItemRid;
                                _rc.wCompNo = _rec.wCompNo;
                                _rc.wYearMth = __curYearMth;
                                //_rc.wCurrCode = "PHP";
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

                        foreach (MiscRowItemModel _rec in AccountingMiscListPhiHKD.ToList()) {
                            foreach (MiscColumnItemModel _itemLst in _rec.ItemList.ToList()) {
                                _rc = new GetAccountingMiscResult();
                                _rc.RecordState = _itemLst.wRid == 0 ? "I" : (_actionType == ActionType.EDIT ? "U" : "D");
                                _rc.RowID = _itemLst.wRid;
                                _rc.wAccountingMiscItemRid = _itemLst.wAccountingMiscItemRid;
                                _rc.wCompNo = _rec.wCompNo;
                                _rc.wYearMth = __curYearMth;
                                //_rc.wCurrCode = "HKD";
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

                        foreach (MiscRowItemModel _rec in AccountingMiscListPhiCNY.ToList()) {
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


                    //foreach (MiscRowItemModel _rec in AccountingMiscListBySpecial.ToList()) {
                    //    foreach (MiscColumnItemModel _itemLst in _rec.ItemList.ToList()) {
                    //        _rc = new GetAccountingMiscResult();
                    //        _rc.RecordState = _itemLst.wRid == 0 ? "I" : (_actionType == ActionType.EDIT ? "U" : "D");
                    //        _rc.RowID = _itemLst.wRid;
                    //        _rc.wAccountingMiscItemRid = _itemLst.wAccountingMiscItemRid;
                    //        _rc.wCompNo = _rec.wCompNo;
                    //        _rc.wYearMth = __curYearMth;
                    //        _rc.wCurrCode = _itemLst.wCurrCode;
                    //        _rc.wRollType = _itemLst.wRollType;
                    //        _rc.wAmt = _itemLst.wAmt;
                    //        _rc.wStatus = 'A';
                    //        _rc.wCrtBy = (long)base.UpdateUserRid;
                    //        _rc.wCrtDt = DateTime.UtcNow.AddHours(8);
                    //        _rc.wUpdby = (long)base.UpdateUserRid;
                    //        _rc.wUpdDt = DateTime.UtcNow.AddHours(8);
                    //        _lst.Add(_rc);
                    //    }
                    //}
                }
                //else {
                //    foreach (MiscRowItemModel _rec in AccountingMiscListByGroup.ToList()) {
                //        foreach (MiscColumnItemModel _itemLst in _rec.ItemList.ToList()) {
                //            _rc = new GetAccountingMiscResult();
                //            _rc.RecordState = _itemLst.wRid == 0 ? "I" : (_actionType == ActionType.EDIT ? "U" : "D");
                //            _rc.RowID = _itemLst.wRid;
                //            _rc.wAccountingMiscItemRid = _itemLst.wAccountingMiscItemRid;
                //            _rc.wCompNo = _rec.wCompNo;
                //            _rc.wYearMth = __curYearMth;
                //            _rc.wCurrCode = _itemLst.wCurrCode;
                //            _rc.wRollType = _itemLst.wRollType;
                //            _rc.wAmt = _itemLst.wAmt;
                //            _rc.wStatus = 'A';
                //            _rc.wCrtBy = (long)base.UpdateUserRid;
                //            _rc.wCrtDt = DateTime.UtcNow.AddHours(8);
                //            _rc.wUpdby = (long)base.UpdateUserRid;
                //            _rc.wUpdDt = DateTime.UtcNow.AddHours(8);
                //            _lst.Add(_rc);
                //        }
                //    }
                //}
                SetAccountingMiscRt _rt = new SetAccountingMiscRt();
                _rt.pLst = _lst.ToArray();
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bIp = LoginInfo.wCurrentIp;

                SetAccountingMiscRp _rp = __repository.SetAccountingMisc(_rt);
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Accounting Misc. Details", ParamIn.bActionType.ToString(), _rp.msg));
                    return false;
                }
                else {
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                    }

                }
            }
            catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Accounting Misc. Details(Save)", ParamIn.bActionType.ToString(), ex.Message));
                return false;
            }
            return true;
        }


        #endregion
    }
}