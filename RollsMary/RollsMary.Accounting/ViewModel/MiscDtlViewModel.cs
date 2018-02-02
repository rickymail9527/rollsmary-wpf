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

        #endregion

        #region Constructor
        public MiscDtlViewModel() {

        }
        #endregion Constructor

        #region public function
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.MISCDTL;
            SetDtlTitleName(Lang.typeMISCDTL_Core);
            base.Set_ViewModel();
        }

        public override void Preload() {
            if (ParamIn != null && ParamIn.bData != null) {
                GetAccountingMiscLstResult _rc = new GetAccountingMiscLstResult();
                _rc = (GetAccountingMiscLstResult)ParamIn.bData;
                __curLocationGrp = _rc.wLocationGrp;
                __curYearMth = _rc.wYearMth;
                LoadMiscTitle();
                LoadSearchPanelData();
                LoadData();
            }            
            base.Preload();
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
                return _spvm;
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
            }
        }

        #endregion

        #region private function

        private void LoadMiscTitle() {
            GetAccountingMiscItemRp _u = __repository.GetAccountingMiscItem(new GetAccountingMiscItemRt { pLocationGrp = __curLocationGrp, pYearMth = __curYearMth, pStatus = 'A' });
            if (_u.wRecordCount > 0 && _u.msg == "OK") {
                AccountingMiscTitle = new ObservableCollection<MiscRowItemModel>();
                MiscItemLst = new ObservableCollection<GetAccountingMiscItemResult>(_u.wLst);
                ObservableCollection<MiscColumnItemModel> _titleColumns = new ObservableCollection<MiscColumnItemModel>();
                foreach (var item in MiscItemLst.Where(q => q.wType == "MISC").OrderBy(s => s.wSeqNo)) {
                    _titleColumns.Add(new MiscColumnItemModel() { wCompNo = 0, wAccountingMiscItemRid = 0, wItemCName = item.wItemCName, wAmt = 0 });
                }
                AccountingMiscTitle.Add(new MiscRowItemModel() { wCompNo = 0, wCompName = "", ItemList = _titleColumns });
            }
        }
        private void LoadSearchPanelData() {
            SearchCompanyLst = new List<Option>();
            SearchMiscItemLst = new List<Option>();
            GetAccountingMiscRp _u = __repository.GetAccountingMisc(new GetAccountingMiscRt { pLocationGrp = __curLocationGrp, pYearMth = __curYearMth, pStatus = 'A' });
            if (_u.wRecordCount > 0 && _u.msg == "OK") {
                List<GetAccountingMiscResult> _miscLst = _u.wLst.ToList();
                var _grpLst = _miscLst.GroupBy(x => new { x.wCompNo, x.wCompName, x.wSortSeq })
                     .Select(cl => new {
                         wCompNo = cl.First().wCompNo,
                         wCompName = cl.First().wCompName,
                         wSortSeq = cl.First().wSortSeq
                     }).ToList();
                foreach (var _rc in _grpLst.OrderBy(s => s.wSortSeq).ToList()) {
                    SearchCompanyLst.Add(new  Option() { Key = _rc.wCompNo.ToString(), Title = _rc.wCompName });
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

        private async void LoadData() {
            IsBusy = true;
            try {

                GetAccountingMiscRp _u = await __repository.GetAccountingMiscAsync(new GetAccountingMiscRt { pLocationGrp = __curLocationGrp, pYearMth = __curYearMth, pStatus = 'A' });
                if (_u.wRecordCount > 0 && _u.msg == "OK") {
                    AccountingMiscList = new ObservableCollection<MiscRowItemModel>();
                    List<GetAccountingMiscResult> _miscLst = _u.wLst.ToList();
                    var _grpLst = _miscLst.GroupBy(x => new { x.wCompNo, x.wCompName, x.wSortSeq })
                               .Select(cl => new {
                                   wCompNo = cl.First().wCompNo,
                                   wCompName = cl.First().wCompName,
                                   wSortSeq = cl.First().wSortSeq
                               }).ToList();

                    foreach (var _row in _grpLst.OrderBy(s => s.wSortSeq)) {
                        ObservableCollection<MiscColumnItemModel> _titleColumns = new ObservableCollection<MiscColumnItemModel>();
                        foreach (var item in MiscItemLst.Where(q => q.wType == "MISC").OrderBy(s => s.wSeqNo)) {
                            decimal _value = 0;
                            long _rid = 0;
                            _value = _miscLst.Where(q => q.wCompNo == _row.wCompNo && q.wAccountingMiscItemRid == item.RowID).Select(s => s.wAmt).FirstOrDefault();
                            _rid = _miscLst.Where(q => q.wCompNo == _row.wCompNo && q.wAccountingMiscItemRid == item.RowID).Select(s => s.RowID).FirstOrDefault();
                            _titleColumns.Add(new MiscColumnItemModel() { wRid = _rid, wCompNo = _row.wCompNo, wAccountingMiscItemRid = item.RowID, wItemCName = "", wAmt = _value });
                        }

                        AccountingMiscList.Add(new MiscRowItemModel() { wCompNo = _row.wCompNo, wCompName = _row.wCompName, ItemList = _titleColumns });
                    }

                }

            } finally {
                IsBusy = false;
            }
            //UpdateRefNum();

        }

        private bool SaveData(ActionType _actionType) {

            try {
                List<GetAccountingMiscResult> _lst = new List<GetAccountingMiscResult>();
                GetAccountingMiscResult _rc = new GetAccountingMiscResult();

                foreach (MiscRowItemModel _rec in AccountingMiscList.ToList()) {
                    foreach (MiscColumnItemModel _itemLst in _rec.ItemList.ToList()) {
                        _rc = new GetAccountingMiscResult();
                        _rc.RecordState = _actionType == ActionType.INSERT ? "I" : (_actionType == ActionType.EDIT ? "U" : "D");
                        _rc.RowID = _itemLst.wRid;
                        _rc.wAccountingMiscItemRid = _itemLst.wAccountingMiscItemRid;
                        _rc.wCompNo = _rec.wCompNo;
                        _rc.wYearMth = __curYearMth;
                        _rc.wAmt = _itemLst.wAmt;
                        _rc.wStatus = 'A';
                        _rc.wCrtBy = (long)base.UpdateUserRid;
                        _rc.wCrtDt = DateTime.UtcNow.AddHours(8);
                        _rc.wUpdby = (long)base.UpdateUserRid;
                        _rc.wUpdDt = DateTime.UtcNow.AddHours(8);
                        _lst.Add(_rc);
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
