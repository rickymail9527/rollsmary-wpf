using CRM.Master.MasterService;
using CRM.Master.Service;
using CRM.Master.View;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace CRM.Master.ViewModel {
    /// <summary>
    /// CRM > 基本管理 > 證件簽發地管理
    /// </summary>
    public class ExpenseSubTypeLstViewModel : ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            __spvm.Cleanup();
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ExpenseSubTypeLstViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties
        private IMasterRepository _repository;
        #endregion private properties

        private ObservableCollection<Option> __expenseTypeLst;
        public ObservableCollection<Option> ExpenseTypeLst {
            get { return this.__expenseTypeLst; }
            set {
                Set(() => ExpenseTypeLst, ref __expenseTypeLst, value);
                RaisePropertyChanged("ExpenseTypeLst");
            }
        }

        private ObservableCollection<Option> __giftTypeLst;
        public ObservableCollection<Option> GiftTypeLst {
            get { return this.__giftTypeLst; }
            set {
                Set(() => GiftTypeLst, ref __giftTypeLst, value);
                RaisePropertyChanged("GiftTypeLst");
            }
        }

        private ObservableCollection<Option> __giftSubtypeLst;
        public ObservableCollection<Option> GiftSubtypeLst {
            get { return this.__giftSubtypeLst; }
            set {
                Set(() => GiftSubtypeLst, ref __giftSubtypeLst, value);
                RaisePropertyChanged("GiftSubtypeLst");
            }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
                RaisePropertyChanged("StatusLst");
            }
        }

        private bool _IsReturnBusy = false;
        public bool IsReturnBusy {
            get { return _IsReturnBusy; }
            set { Set(() => IsReturnBusy, ref _IsReturnBusy, value); }
        }

        public bool IsChinese {
            get { return SysInfo.LANGUAGE.Equals("CHN_T"); }
        }

        private UcPagerViewModel _UcPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    // _UcPagerVM.PageSize = 999;
                    _UcPagerVM.PageNum = 1;
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }

        public ExpenseSubTypeLstViewModel(IMasterRepository pRepository) {
            _repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.EXPENSESUBTYPELST;
            ModuleTitle = "EXPENSESUBTYPELST";
            TitleName = Lang.typeEXPENSESUBTYPELST_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            //Set_CommandEnable(CommandLst.SearchCommand, true);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            //Set_CommandEnable(CommandLst.AddCommand, true);
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.SaveCommand, false);
            LoadExpenseSubtypeData();
            base.Preload();
        }

        #region Command

        #region ResetCommand
        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.Reset();
            }
            __key1 = "";
            __statusKey2 = " ";
            __txt1 = "";
            __txt2 = "";
            LoadExpenseSubtypeData();
            base.Run_ResetCommand();
        }
        #endregion

        #region SearchCommand
        public override bool Before_SearchCommand() {
            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr = __spvm.GetSearchStr();

            __key1 = __spvm.UcList1VM.Key;
            __statusKey2 = __spvm.UcList2VM.Key;
            __txt1 = __spvm.wText1;
            __txt2 = __spvm.wText2;

            _UcPagerVM.PageNum = 1;
            //LoadExpenseSubtypeData(); This command is run inside __UcPagerVM Property Changed.
            base.Run_SearchCommand();
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bData = ExpenseSubtypeData, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.EXPENSESUBTYPEDTL };

            CreatePopup(typeof(ExpenseSubtypeDtlView), "", _param, true, ActionType.UPDATE);

            LoadExpenseSubtypeData();

            base.Run_AddCommand();
        }

        #endregion

        #region EditExpenseSubtypeCommand
        private ICommand _editExpenseSubtype;
        public ICommand editExpenseSubtype {
            get {
                if (_editExpenseSubtype == null) {
                    _editExpenseSubtype = new RelayCommand<object>((param) => EditExpenseSubtype(param));
                }
                return _editExpenseSubtype;
            }
        }
        private void EditExpenseSubtype(object pRecord) {

            GetExpenseSubtype_MasterResult result = pRecord as GetExpenseSubtype_MasterResult;

            ModelBase _param = new ModelBase() { bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.EXPENSESUBTYPEDTL };

            CreatePopup(typeof(ExpenseSubtypeDtlView), "", _param, true, ActionType.UPDATE);

            LoadExpenseSubtypeData();

        }
        #endregion

        #region RemoveExpenseSubtype
        private ICommand _removeExpenseSubtype;
        public ICommand removeExpenseSubtype {
            get {
                if (_removeExpenseSubtype == null)
                    _removeExpenseSubtype = new RelayCommand<object>((param) => RemoveExpenseSubtype(param));
                return _removeExpenseSubtype;
            }
        }

        private void RemoveExpenseSubtype(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
            }
        }
        #endregion

        private void OnDeleteData(GetExpenseSubtype_MasterResult pRecord) {
            IsBusy = true;
            try {
                GetExpenseSubtype_MasterResult result = pRecord;
                List<SetExpenseSubtypeResult> list = new List<SetExpenseSubtypeResult>();
                list.Add(
                    new SetExpenseSubtypeResult {
                        RowId = result.RowID,
                        wUpdBy = result.wUpdBy,
                        wStatus = 'A'
                    });
                SetExpenseSubtypeRt rt = new SetExpenseSubtypeRt();
                rt.pLst = list.ToArray();
                rt.bActionType = 'D';
                _repository.SetExpenseSubtype(rt, ActionType.DELETE);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Service Counter Contact Delete", ex.Message));
            } finally {
                IsBusy = false;
            }

            LoadExpenseSubtypeData();
        }


        #region ProcessAction
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteData(pParam.bData as GetExpenseSubtype_MasterResult);
        }
        #endregion

        #endregion

        #region Data Binding
        private ObservableCollection<GetExpenseSubtype_MasterResult> __ExpenseSubtypeData;
        public ObservableCollection<GetExpenseSubtype_MasterResult> ExpenseSubtypeData {
            get { return __ExpenseSubtypeData; }
            set { Set(() => ExpenseSubtypeData, ref __ExpenseSubtypeData, value); }
        }

        #endregion

        char CurrentLineGrp {
            get { return Convert.ToChar(string.IsNullOrEmpty(LoginInfo.wLineGrp) ? " " : LoginInfo.wLineGrp); }
        }

        #region Function

        private string __key1 = "";
        private string __statusKey2 = " ";
        private string __txt1 = "";
        private string __txt2 = "";

        private async void LoadExpenseSubtypeData() {
            IsBusy = true;
            try {
                GetExpenseSubtypeRt _rt = new GetExpenseSubtypeRt() {
                    wExpenseTypeId = Convert.ToInt64(string.IsNullOrEmpty(__key1) ? "0" : __key1),
                    pCode = string.IsNullOrEmpty(__txt1) ? "" : __txt1,
                    pName = string.IsNullOrEmpty(__txt2) ? "" : __txt2,
                    pLangcd = LoginInfo.wUsrSysLang,
                    pStatus = (string.IsNullOrEmpty(__statusKey2) ? "" : __statusKey2),
                    bPageNum = _UcPagerVM.PageNum,
                    bPageSize = _UcPagerVM.PageSize
                };
                GetExpenseSubtypeRp _u = await _repository.GetExpenseSubtypeAsync(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetExpenseSubtype_MasterResult[] _lst = _u.wLst;
                        string _sort = _UcPagerVM.SortParam ?? "";
                        if (!string.IsNullOrEmpty(_sort)) {
                            if (_sort.IndexOf("|wCode_DESC|") == 0) {//wCode
                                _lst = _lst.OrderByDescending(s => s.wCode).ToArray();
                            } else if (_sort.IndexOf("|wCode|") == 0) {
                                _lst = _lst.OrderBy(s => s.wCode).ToArray();
                            } else if (_sort.IndexOf("|wName_DESC|") == 0) {//wName
                                _lst = _lst.OrderByDescending(s => s.wName).ToArray();
                            } else if (_sort.IndexOf("|wName|") == 0) {
                                _lst = _lst.OrderBy(s => s.wName).ToArray();
                            } else if (_sort.IndexOf("|wExpenseTypeName_DESC|") == 0) {//wName
                                _lst = _lst.OrderByDescending(s => s.wExpenseTypeName).ToArray();
                            } else if (_sort.IndexOf("|wExpenseTypeName|") == 0) {
                                _lst = _lst.OrderBy(s => s.wExpenseTypeName).ToArray();
                            } else if (_sort.IndexOf("|wExpCat_DESC|") == 0) { //wExpCat
                                _lst = _lst.OrderByDescending(s => s.wExpCat).ToArray();
                            } else if (_sort.IndexOf("|wExpCat|") == 0) {
                                _lst = _lst.OrderBy(s => s.wExpCat).ToArray();
                            } else if (_sort.IndexOf("|wGiftType_DESC|") == 0) {//wGiftType
                                _lst = _lst.OrderByDescending(s => s.wGiftType).ToArray();
                            } else if (_sort.IndexOf("|wGiftType|") == 0) {
                                _lst = _lst.OrderBy(s => s.wGiftType).ToArray();
                            } else if (_sort.IndexOf("|wGiftSubtype_DESC|") == 0) { //wGiftSubtype
                                _lst = _lst.OrderByDescending(s => s.wGiftSubtype).ToArray();
                            } else if (_sort.IndexOf("|wGiftSubtype|") == 0) {
                                _lst = _lst.OrderBy(s => s.wGiftSubtype).ToArray();
                            } else if (_sort.IndexOf("|wStatus_DESC|") == 0) { //wStatus
                                _lst = _lst.OrderByDescending(s => s.wStatus).ToArray();
                            } else if (_sort.IndexOf("|wStatus|") == 0) {
                                _lst = _lst.OrderBy(s => s.wStatus).ToArray();
                            } else if (_sort.IndexOf("|wSeqNo_DESC|") == 0) { //wSeqNo
                                _lst = _lst.OrderByDescending(s => s.wSeqNo).ToArray();
                            } else if (_sort.IndexOf("|wSeqNo|") == 0) {
                                _lst = _lst.OrderBy(s => s.wSeqNo).ToArray();
                            } else if (_sort.IndexOf("|wUpdDt_DESC|") == 0) { //wUpdDt
                                _lst = _lst.OrderByDescending(s => s.wUpdDt).ToArray();
                            } else if (_sort.IndexOf("|wUpdDt|") == 0) {
                                _lst = _lst.OrderBy(s => s.wUpdDt).ToArray();
                            } else if (_sort.IndexOf("|wUpdByCName_DESC|") == 0) { //wUpdBy
                                _lst = _lst.OrderByDescending(s => s.wUpdByCName).ToArray();
                            } else if (_sort.IndexOf("|wUpdByCName|") == 0) {
                                _lst = _lst.OrderBy(s => s.wUpdByCName).ToArray();
                            }
                        }
                        ExpenseSubtypeData = new ObservableCollection<GetExpenseSubtype_MasterResult>(_lst);
                        _UcPagerVM.RecordCount = ExpenseSubtypeData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (__spvm != null) {
                            __spvm.ShowShortSearchPanel();
                        }
                    } else {
                        _UcPagerVM.RecordCount = 0;
                        if (ExpenseSubtypeData != null)
                            ExpenseSubtypeData.Clear();

                        _UcPagerVM.RecordCount = 0;
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }

            } catch (Exception ex) {

                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }

        }

        private void LoadExpenseTypeData() {
            ObservableCollection<Option> _expenseTypeLst = new ObservableCollection<Option>();
            GetExpenseTypeRt _rt = new GetExpenseTypeRt() {
                pwExpenseCategory = " ",
                pwCode = "",
                pName = "",
                pStatus = "A",
                pwLangCd = LoginInfo.wUsrSysLang,
                bPageNum = 1,
                bPageSize = 999
            };
            GetExpenseTypeRp _u = _repository.GetExpenseType(_rt);

            _expenseTypeLst.Add(new Option { Title = string.Empty, Key = "0" });
            if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                foreach (GetExpenseType_MasterResult result in _u.wLst)
                    _expenseTypeLst.Add(new Option { Title = result.wCode + " - " + result.wName, Key = result.RowID.ToString() });
            }
            ExpenseTypeLst = _expenseTypeLst;
        }
        #endregion

        private void LoadStatus() {
            IsBusy = true;
            try {
                StatusLst = Helper.Utils.GetLookupList("COMMON_STATUS");

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        #region UC

        //Search Panel Binding
        private SearchPanelViewModel __spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__spvm == null) {
                    __spvm = new SearchPanelViewModel(this.FunctionCd);
                    __spvm.SearchPanelModel = new List<SearchPanelModel>();

                    LoadExpenseTypeData();
                    LoadStatus();
                    __spvm.SearchPanelModel.Add(
                       new SearchPanelModel {
                           pControl = SearchControl.UcList1,
                           pUcList_ItemListName = Lang.wExpenseType,
                           pVisibility = true,
                           pSeq = 1,
                           pParentPanel = ParentPanel.NormalPanel,
                           pUcList_ItemList = ExpenseTypeLst.ToList(),
                           pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                           pUcList_ShowType = UcListShowType.ComboBox
                       });

                    __spvm.SearchPanelModel.Add(
                   new SearchPanelModel {
                       pControl = SearchControl.Text1,
                       pSeq = 2,
                       pVisibility = true,
                       pParentPanel = ParentPanel.NormalPanel,
                       pText_Text = Lang.wCode

                   });

                    __spvm.SearchPanelModel.Add(
                       new SearchPanelModel {
                           pControl = SearchControl.Text2,
                           pSeq = 3,
                           pVisibility = true,
                           pParentPanel = ParentPanel.NormalPanel,
                           pText_Text = Lang.wName

                       });

                    __spvm.SearchPanelModel.Add(
                      new SearchPanelModel {
                          pControl = SearchControl.UcList2,
                          pSeq = 4,
                          pVisibility = true,
                          pParentPanel = ParentPanel.NormalPanel,
                          pUcList_ItemListName = Lang.wStatus,
                          pUcList_ItemList = StatusLst.ToList(),
                          pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                          pUcList_ShowType = UcListShowType.ComboBox

                      });
                }
                return __spvm;
            }
        }
        #endregion

        #region UcPagerVM
        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    LoadExpenseSubtypeData();
                    break;
            }
        }

        #endregion

    }
}
