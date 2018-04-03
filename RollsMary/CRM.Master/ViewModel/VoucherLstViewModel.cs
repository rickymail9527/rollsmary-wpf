using CRM.Master.MasterService;
using CRM.Master.Service;
using CRM.Master.View;
using CRM.Share.Helper;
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
using System.ComponentModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace CRM.Master.ViewModel {
    /// <summary>
    /// CRM > 基本管理 > 證件簽發地管理
    /// </summary>
    public class VoucherLstViewModel : ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__UcPagerVM != null) {
                __UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                __UcPagerVM.Cleanup();
            }
            __spvm.Cleanup();
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<VoucherLstViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties
        private char? __statusKey;
        private IMasterRepository _repository;
        private long? __corporateRIDKey;
        private long? __counterRIDKey;
        private long? __voucherRefNoKey;
        private string __voucherTypeKey;
        #endregion private properties

        private UcPagerViewModel __UcPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__UcPagerVM == null) {
                    __UcPagerVM = new UcPagerViewModel();
                    // __UcPagerVM.PageSize = 999;
                    __UcPagerVM.PageNum = 1;
                    __UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return __UcPagerVM;
            }
        }

        public VoucherLstViewModel(IMasterRepository pRepository) {
            _repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.VOUCHERLST;
            ModuleTitle = "VOUCHERLST";
            TitleName = Lang.typeVOUCHERLST_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {

            //Set_CommandEnable(CommandLst.SearchCommand, true);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            //Set_CommandEnable(CommandLst.AddCommand, true);
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.SaveCommand, false);

            #region Custom Query
            CustomQueryData.VisibleColumn = new Option();
            CustomQueryData.VisibleColumn.PropertyChanged -= OnUcList5VMItemPropertyChanged;
            CustomQueryData.VisibleColumn.PropertyChanged += OnUcList5VMItemPropertyChanged;
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, __spvm, LoginInfo.wUsrSysLang, typeof(GetVoucher_MasterResult));

            //Avoid repeating property change after StartLoadingCustomQueryView
            __spvm.PropertyChanged -= SPVM_PropertyChanged;
            __spvm.PropertyChanged += SPVM_PropertyChanged;

            if (__spvm.ItemList.Where(obj => obj.IsSelected).FirstOrDefault() != null)
                AddPropertyChangedForColumnCheckBox();

            SortedCustomQueryColumn = CustomQueryData.SortedColumn;
            SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
            SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

            GetFilterResult(__spvm.ItemList.Where(obj => obj.IsSelected).FirstOrDefault() == null);
            #endregion

            //LoadVoucherData();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        #region Command

        #region ResetCommand
        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.Reset();
            }

            #region Custom Query
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, __spvm, LoginInfo.wUsrSysLang, typeof(GetVoucher_MasterResult));

            SortedCustomQueryColumn = CustomQueryData.SortedColumn;
            SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
            SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

            GetFilterResult(__spvm.ItemList.Where(obj => obj.IsSelected).FirstOrDefault() == null);
            #endregion

            LoadVoucherData();
            base.Run_ResetCommand();
        }
        #endregion

        #region SearchCommand
        public override bool Before_SearchCommand() {
            SearchStr = __spvm.GetSearchStr();
            //__PageAgentCodeIn = __spvm.UcAgentCodeVM.wAgentCodeIn;

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            GetFilterResult(false);
            SearchStr_Org = __spvm.GetSearchStr();
            __UcPagerVM.PageNum = 1;
            //LoadVoucherData(); This command is run inside __UcPagerVM Property Changed.
            base.Run_SearchCommand();
        }

        public override void Run_AddCommand() {

            //ModelBase _param = new ModelBase() { bData = team, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.TEAMMEMBERDTL, bRowID = (pRecord as GetTeamListResult).RowId };
            ModelBase _param = new ModelBase() { bData = VoucherData, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.VOUCHERDTL };

            //CreatePage(typeof(VoucherDtlView).Module.Name, typeof(VoucherDtlView).FullName, _param.bFunctionCd, _param, _param.bActionType);
            CreatePopup(typeof(VoucherDtlView), "", _param, true, _param.bActionType);

            Run_Base_Command(CommandLst.SearchCommand);
        }

        #endregion

        #region PassportIssuedCommand

        #region RemoveVoucherCommand
        private ICommand _removeVoucher;
        public ICommand removeVoucher {
            get {
                if (_removeVoucher == null)
                    _removeVoucher = new RelayCommand<object>((param) => RemoveVoucher(param));
                return _removeVoucher;
            }
        }

        private void RemoveVoucher(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
            }
        }
        #endregion

        private void OnDeleteData(GetVoucher_MasterResult pRecord) {
            IsBusy = true;
            try {
                GetVoucher_MasterResult result = pRecord;
                List<SetVoucherResult> list = new List<SetVoucherResult>();
                list.Add(
                    new SetVoucherResult {
                        RowID = result.RowID,
                        wVoucherStatus = 'C',
                        wStatus = 'T',
                        wUpdBy = base.UpdateUserRid ?? 0
                    });
                SetVoucherRt rt = new SetVoucherRt();
                rt.bIp = LoginInfo.wCurrentIp;
                rt.pLst = list.ToArray();
                rt.bActionType = 'D';
                _repository.SetVoucher(rt, ActionType.DELETE);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Voucher Delete", ex.Message));
            } finally {
                IsBusy = false;
            }

            LoadVoucherData();
        }

        #region ProcessAction
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteData(pParam.bData as GetVoucher_MasterResult);
        }
        #endregion

        #endregion

        #region EditVoucherCommand
        private ICommand _editVoucher;
        public ICommand editVoucher {
            get {
                if (_editVoucher == null) {
                    _editVoucher = new RelayCommand<object>((param) => EditVoucher(param));
                }
                return _editVoucher;
            }
        }
        private void EditVoucher(object pRecord) {
            GetVoucher_MasterResult _result = pRecord as GetVoucher_MasterResult;
            ModelBase _param = new ModelBase() { bRowID = _result.RowID, bData = _result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.VOUCHERDTL };
            CreatePopup(typeof(VoucherDtlView), "", _param, true, ActionType.UPDATE);
            LoadVoucherData();
        }
        #endregion

        #endregion

        private ObservableCollection<Option> _counterLst;
        public ObservableCollection<Option> CounterLst {
            get { return this._counterLst; }
            set {
                Set(() => CounterLst, ref _counterLst, value);
            }
        }

        private ObservableCollection<Option> __compLineGrpLst;
        public ObservableCollection<Option> CompLineGrpLst {
            get { return this.__compLineGrpLst; }
            set {
                Set(() => CompLineGrpLst, ref __compLineGrpLst, value);
            }
        }

        private ObservableCollection<Option> __voucherTypeLst;
        public ObservableCollection<Option> VoucherTypeLst {
            get { return this.__voucherTypeLst; }
            set {
                Set(() => VoucherTypeLst, ref __voucherTypeLst, value);
            }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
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

        #region Data Binding
        private ObservableCollection<GetVoucher_MasterResult> __VoucherData;
        public ObservableCollection<GetVoucher_MasterResult> VoucherData {
            get { return __VoucherData; }
            set { Set(() => VoucherData, ref __VoucherData, value); }
        }

        #region Custom Query
        private CustomQueryView __customQueryData;
        public CustomQueryView CustomQueryData {
            get {
                if (__customQueryData == null)
                    __customQueryData = new CustomQueryView();
                return __customQueryData;
            }
        }

        private Option __visibleCustomQueryColumn;
        public Option VisibleCustomColumn {
            get { return __visibleCustomQueryColumn; }
            set {
                Set(() => VisibleCustomColumn, ref __visibleCustomQueryColumn, value);
                RaisePropertyChanged("VisibleCustomColumn");
            }
        }

        private string __sortedCustomQueryColumn = "";
        public string SortedCustomQueryColumn {
            get { return __sortedCustomQueryColumn; }
            set {
                Set(() => SortedCustomQueryColumn, ref __sortedCustomQueryColumn, value);
            }
        }

        private bool __sortedCustomQueryColumnAcsc = false;
        public bool SortedCustomQueryColumnAcsc {
            get { return __sortedCustomQueryColumnAcsc; }
            set {
                Set(() => SortedCustomQueryColumnAcsc, ref __sortedCustomQueryColumnAcsc, value);
            }
        }

        private string __sortedCustomQueryColumnName = "";
        public string SortedCustomQueryColumnName {
            get { return __sortedCustomQueryColumnName; }
            set {
                Set(() => SortedCustomQueryColumnName, ref __sortedCustomQueryColumnName, value);
            }
        }
        #endregion

        #endregion

        char CurrentLineGrp {
            get { return Convert.ToChar(string.IsNullOrEmpty(LoginInfo.wLineGrp) ? " " : LoginInfo.wLineGrp); }
        }

        #region Function
        private async void LoadVoucherData() {
            IsBusy = true;
            try {
                GetVoucherRp _u = await _repository.GetVoucherAsync(new GetVoucherRt {
                    pCounterRID = __counterRIDKey,
                    pCorpordateRID = __corporateRIDKey,
                    pVoucherRefNo = __voucherRefNoKey,
                    pVoucherType = __voucherTypeKey,
                    pStatus = __statusKey,
                    bPageSize = __UcPagerVM.PageSize,
                    bPageNum = __UcPagerVM.PageNum,
                    bLangCd = LoginInfo.wUsrSysLang,
                    pFromVoucherRefNo = null,
                    pToVoucherRefNo = null,
                    pSort = SortedCustomQueryColumn,
                    bIp = LoginInfo.wCurrentIp
                });

                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetVoucher_MasterResult[] _lst = _u.wLst;
                        string _sort = __UcPagerVM.SortParam ?? "";
                        if (!string.IsNullOrEmpty(_sort)) {
                            if (_sort.IndexOf("|wVoucherCounterCName_DESC|") == 0) {//wVoucherCounterCName
                                _lst = _lst.OrderByDescending(s => s.wVoucherCounterCName).ToArray();
                            } else if (_sort.IndexOf("|wVoucherCounterCName|") == 0) {
                                _lst = _lst.OrderBy(s => s.wVoucherCounterCName).ToArray();
                            } else if (_sort.IndexOf("|wVoucherCorporateCName_DESC|") == 0) {//wVoucherCorporateCName
                                _lst = _lst.OrderByDescending(s => s.wVoucherCorporateCName).ToArray();
                            } else if (_sort.IndexOf("|wVoucherCorporateCName|") == 0) {
                                _lst = _lst.OrderBy(s => s.wVoucherCorporateCName).ToArray();
                            } else if (_sort.IndexOf("|txtNumber_DESC|") == 0) { //wVoucherRefNo
                                _lst = _lst.OrderByDescending(s => s.wVoucherRefNo).ToArray();
                            } else if (_sort.IndexOf("|txtNumber|") == 0) {
                                _lst = _lst.OrderBy(s => s.wVoucherRefNo).ToArray();
                            } else if (_sort.IndexOf("|wType_DESC|") == 0) { //wVoucherType
                                _lst = _lst.OrderByDescending(s => s.wVoucherType).ToArray();
                            } else if (_sort.IndexOf("|wType|") == 0) {
                                _lst = _lst.OrderBy(s => s.wVoucherType).ToArray();
                            } else if (_sort.IndexOf("|wValue_DESC|") == 0) { //wVoucherValueStr
                                _lst = _lst.OrderByDescending(s => s.wVoucherValueStr).ToArray();
                            } else if (_sort.IndexOf("|wValue|") == 0) {
                                _lst = _lst.OrderBy(s => s.wVoucherValueStr).ToArray();
                            } else if (_sort.IndexOf("|wRemark_DESC|") == 0) { //wRemark
                                _lst = _lst.OrderByDescending(s => s.wRemark).ToArray();
                            } else if (_sort.IndexOf("|wRemark|") == 0) {
                                _lst = _lst.OrderBy(s => s.wRemark).ToArray();
                            } else if (_sort.IndexOf("|wStatus_DESC|") == 0) { //wStatus
                                _lst = _lst.OrderByDescending(s => s.wVoucherStatus).ToArray();
                            } else if (_sort.IndexOf("wStatus|") == 0) {
                                _lst = _lst.OrderBy(s => s.wVoucherStatus).ToArray();
                            } else if (_sort.IndexOf("|wUpdByCName_DESC|") == 0) { //wUpdBy
                                _lst = _lst.OrderByDescending(s => s.wUpdByCName).ToArray();
                            } else if (_sort.IndexOf("|wUpdByCName|") == 0) {
                                _lst = _lst.OrderBy(s => s.wUpdByCName).ToArray();
                            }
                        }
                        VoucherData = new ObservableCollection<GetVoucher_MasterResult>(_lst.OrderByDescending(s => s.wVoucherRefNo).ToArray());
                        __UcPagerVM.RecordCount = VoucherData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (__spvm != null) {
                            __spvm.ShowShortSearchPanel();
                        }

                    } else {
                        __UcPagerVM.RecordCount = 0;
                        if (VoucherData != null)
                            VoucherData.Clear();

                        __UcPagerVM.RecordCount = 0;
                        ShowMessage(DialogType.Information, string.Format("{1} - {0}", Lang.wVoucher, Lang.global_msgNoRecord));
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

        private async Task<GetVoucher_MasterResult[]> LoadVoucherData(int pageNum, int pageSize) {
            try {
                GetVoucherRp _u = await _repository.GetVoucherAsync(new GetVoucherRt {
                    pCounterRID = __counterRIDKey,
                    pCorpordateRID = __corporateRIDKey,
                    pVoucherRefNo = __voucherRefNoKey,
                    pVoucherType = __voucherTypeKey,
                    pStatus = __statusKey,
                    bPageSize = pageSize,
                    bPageNum = pageNum,
                    bLangCd = LoginInfo.wUsrSysLang,
                    pFromVoucherRefNo = null,
                    pToVoucherRefNo = null,
                    pSort = SortedCustomQueryColumn,
                    bIp = LoginInfo.wCurrentIp
                });

                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        var list = _u.wLst.OrderByDescending(s => s.wVoucherRefNo).ToArray();
                        return list;
                    } else {
                        ShowMessage(DialogType.Information, string.Format("{1} - {0}", Lang.wVoucher, Lang.global_msgNoRecord));
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }

            } catch (Exception ex) {

                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
            return null;
        }

        private void LoadCounterData() {
            IsBusy = true;
            try {
                ObservableCollection<Option> list = new ObservableCollection<Option>();
                GetServiceCounterRp _u = _repository.GetServiceCounter(new GetServiceCounterRt() {
                    @pDefaultHotelCode = "",
                    @pName = "",
                    @pStatus = ' ',
                    bPageSize = 999,
                    bIp = LoginInfo.wCurrentIp
                });
                list.Add(new Option { Title = string.Empty, Key = "0" });
                if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                    foreach (GetServiceCounterResult result in _u.wLst.Where(x => x.wStatus.Equals('A')))
                        list.Add(new Option { Title = result.wCode + " - " + result.wName, Key = result.RowID.ToString() });
                }
                CounterLst = list;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadCompanyLineGrp() {
            IsBusy = true;
            try {
                ObservableCollection<Option> list = new ObservableCollection<Option>();
                GetCmpLineGrpRp _u = _repository.GetCmpLineGrp();
                list.Add(new Option { Title = string.Empty, Key = "0" });
                if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                    foreach (GetCompanyLineGrp_MasterResult result in _u.wLst) {
                        string name;
                        if (LoginInfo.wUsrSysLang.ToLower() == "en-gb") {
                            name = result.wLineGrpCompEName;
                            if (string.IsNullOrEmpty(name))
                                name = result.wLineGrpCompCName;
                        } else {
                            name = result.wLineGrpCompCName;
                            if (string.IsNullOrEmpty(name))
                                name = result.wLineGrpCompEName;
                        }

                        list.Add(new Option { Title = name, Key = result.RowID.ToString() });
                    }
                }
                CompLineGrpLst = list;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadVoucherTypeList() {
            VoucherTypeLst = Helper.Utils.GetLookupList("VOUCHER_TYPE");
        }

        private void LoadStatus() {
            StatusLst = Helper.Utils.GetLookupList("VOUCHER_STATUS", false);
            StatusLst.Insert(0, new Option() { Title = string.Empty, Key = " " });
        }

        #region Custom Query
        /// <summary>
        /// Event SPVM_PropertyChanged will handle spvm property notification
        /// This must be created before event OnSPVMSelectedItemPropertyChanged so that category notification can be received
        /// </summary>
        /// <param name="sender"></param>
        /// <param name="e"></param>
        private void SPVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            SearchPanelViewModel _item = sender as SearchPanelViewModel;
            if (e.PropertyName != "SelectedItem" || _item.SelectedItem == null)
                return;

            _item.SelectedItem.PropertyChanged -= OnSPVMSelectedItemPropertyChanged;
            _item.SelectedItem.PropertyChanged += OnSPVMSelectedItemPropertyChanged;
        }

        /// <summary>
        /// Event OnSPVMSelectedItemPropertyChanged will handle category selection
        /// However, reset will also trigger this method
        /// </summary>
        /// <param name="sender"></param>
        /// <param name="e"></param>
        private void OnSPVMSelectedItemPropertyChanged(object sender, PropertyChangedEventArgs e) {
            try {
                CustomQueryData.StartLoadingCustomQueryView(false, FunctionCd, __spvm, LoginInfo.wUsrSysLang, typeof(GetVoucher_MasterResult), "", 0, (sender as Option).Key);
                if ((sender as Option).Key != "")
                    AddPropertyChangedForColumnCheckBox();

                SortedCustomQueryColumn = CustomQueryData.SortedColumn;
                SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
                SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

                Run_Base_Command(CommandLst.SearchCommand);
                __spvm.RefreshLayout();
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        /// <summary>
        /// Method AddPropertyChangedForColumnCheckBox add handler for all check boxes
        /// </summary>
        private void AddPropertyChangedForColumnCheckBox() {
            try {
                foreach (Option _item in __spvm.UcList5VM.ItemList.ToList()) {
                    _item.PropertyChanged -= OnUcList5VMItemPropertyChanged;
                    _item.PropertyChanged += OnUcList5VMItemPropertyChanged;
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        /// <summary>
        /// Event OnUcList5VMItemPropertyChanged will listen to all column check boxes
        /// It will also be useful when initialize the column check boxes list
        /// </summary>
        /// <param name="sender"></param>
        /// <param name="e"></param>
        private void OnUcList5VMItemPropertyChanged(object sender, PropertyChangedEventArgs e) {
            try {
                VisibleCustomColumn = null;
                VisibleCustomColumn = sender as Option;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }
        #endregion

        private void GetFilterResult(bool pIsInit) {
            long _tmpVoucherRefNoKey = 0;
            __statusKey = null;
            __corporateRIDKey = null;
            __counterRIDKey = null;
            __voucherRefNoKey = null;
            __voucherTypeKey = null;

            if (!pIsInit) {
                __counterRIDKey = long.Parse(__spvm.UcList1VM.Key);
                __corporateRIDKey = long.Parse(__spvm.UcList2VM.Key);
                if (long.TryParse(__spvm.wText1, out _tmpVoucherRefNoKey))
                    __voucherRefNoKey = _tmpVoucherRefNoKey;
                __voucherTypeKey = __spvm.UcList3VM.Key;
                __statusKey = char.Parse(__spvm.UcList4VM.Key);
            }
        }

        #endregion

        #region UC

        //Search Panel Binding
        private SearchPanelViewModel __spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__spvm == null) {
                    // Assign ItemList later in Preload()
                    __spvm = new SearchPanelViewModel(this.FunctionCd) {
                        ItemList = new DataList<Option>(),
                        SelectedItem = new Option(),
                        ItemListConfig = true
                    };
                    __spvm.SearchPanelModel = new List<SearchPanelModel>();

                    LoadCounterData();
                    LoadCompanyLineGrp();
                    LoadVoucherTypeList();
                    LoadStatus();

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pCounterRID",
                            pControl = SearchControl.UcList1,
                            pSeq = 1,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = CounterLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryVoucherCounterCName,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pCorporateRID",
                            pControl = SearchControl.UcList2,
                            pSeq = 2,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = CompLineGrpLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryVoucherCorporateCName,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pVoucherRefNo",
                            pControl = SearchControl.Text1,
                            pSeq = 3,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pText_Text = Lang.txtQueryVoucherRefNo
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pVoucherType",
                            pControl = SearchControl.UcList3,
                            pSeq = 4,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemListName = Lang.txtQueryVoucherType,
                            pUcList_ItemList = VoucherTypeLst.ToList(),
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pwStatus",
                            pControl = SearchControl.UcList4,
                            pSeq = 5,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemListName = Lang.txtQueryVoucherStatus,
                            pUcList_ItemList = StatusLst.ToList(),
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    // Assign ItemList later in Preload()
                    // Name must be CustomQueryView
                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "CustomQueryView",
                            pControl = SearchControl.UcList5,
                            pUcList_ItemListName = Lang.txtVisibleColumn,
                            pVisibility = true,
                            pSeq = 6,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = new List<Option>(),
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Multiple,
                            pUcList_ShowType = UcListShowType.CheckBox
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
                    if (SearchStr_Org != __spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadVoucherData();
                    }

                    break;
            }
        }

        #endregion

        #region 匯出全部
        public async override void Run_ListViewExportAllCommand(object pListView) {
            this.IsBusy = true;

            var list = await this.LoadVoucherData(1, int.MaxValue);
            if (list?.Any() == true) {
                RollsMary.Share.Helper.Report.ExportToExcel.ExportFromListView<GetVoucher_MasterResult>(pListView as ListView, list);
            }

            base.Run_ListViewExportAllCommand(pListView);

            this.IsBusy = false;
        }
        #endregion
    }
}
