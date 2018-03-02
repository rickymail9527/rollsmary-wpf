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
using System.Windows;
using System.Windows.Input;

namespace CRM.Master.ViewModel {
    public class PersonLstViewModel : MvvmObserver {

        #region private properties
        private char? __statusKey = ' ';
        private IMasterRepository _repository;
        private string __agentCodeInKey = string.Empty;
        private string __cNameKey = string.Empty;
        private string __eNameKey = string.Empty;
        private string __englishPinyinKey = string.Empty;
        private string __idNoKey = string.Empty;
        private string __roleKey = string.Empty;
        #endregion private properties

        #region Command

        #region ResetCommand
        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.Reset();
            }

            #region Custom Query
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, __spvm, LoginInfo.wUsrSysLang, typeof(GetPersonAuth_MasterResult));

            SortedCustomQueryColumn = CustomQueryData.SortedColumn;
            SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
            SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

            GetFilterResult(__spvm.ItemList.Where(obj => obj.IsSelected).FirstOrDefault() == null);
            #endregion

            LoadPersonAuthData();
            base.Run_ResetCommand();
        }
        #endregion

        #region SearchCommand
        public override bool Before_SearchCommand() {
            //SearchStr = __spvm.GetSearchStr();
            return base.Before_SearchCommand();
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bData = PersonData, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.PERSONDTL };

            if (IsClientSettingInfo)
                _param.bPageActionType = "ClientSettingPageGridList";

            CreatePopup(typeof(PersonDtlView), "", _param, true, ActionType.UPDATE);
            LoadPersonAuthData();
            base.Run_AddCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr = __spvm.GetSearchStr();
            GetFilterResult(false);
            _UcPagerVM.PageNum = 1;
            //LoadPersonAuthData(); This command is run inside UcPagerVM property changed
            base.Run_SearchCommand();
        }
        #endregion

        #region PassportIssuedCommand

        #region RemovePersonCommand

        #region EditPersonCommand
        private ICommand _editPerson;
        public ICommand editPerson {
            get {
                if (_editPerson == null) {
                    _editPerson = new RelayCommand<object>((param) => EditPerson(param));
                }
                return _editPerson;
            }
        }
        private void EditPerson(object pRecord) {
            var result = pRecord as GetPersonAuth_MasterResult;
            ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.PERSONDTL };

            if (IsClientSettingInfo)
                _param.bPageActionType = "ClientSettingPageGridList";

            CreatePopup(typeof(PersonDtlView), "", _param, true, ActionType.UPDATE);
            LoadPersonAuthData();
        }
        #endregion

        private ICommand _removePerson;
        public ICommand removePerson {
            get {
                if (_removePerson == null)
                    _removePerson = new RelayCommand<object>((param) => RemovePerson(param));
                return _removePerson;
            }
        }

        private void RemovePerson(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
            }
        }
        #endregion

        private void OnDeleteData(GetPersonAuth_MasterResult pRecord) {
            IsBusy = true;
            try {
                GetPersonAuth_MasterResult result = pRecord;
                List<SetPersonResult> list = new List<SetPersonResult>();
                list.Add(
                    new SetPersonResult {
                        RowID = result.RowID,
                        wStatus = 'A',
                        wGender = 'M',
                        wUpdBy = base.UpdateUserRid ?? 0,
                    });
                SetPersonRt rt = new SetPersonRt();
                rt.bIp = LoginInfo.wCurrentIp;
                rt.pLst = list.ToArray();
                rt.bActionType = 'D';
                _repository.SetPerson(rt, ActionType.DELETE);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Person Delete", ex.Message));
            } finally {
                IsBusy = false;
            }

            LoadPersonAuthData();
        }


        #region ProcessAction
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteData(pParam.bData as GetPersonAuth_MasterResult);
        }
        #endregion

        #endregion

        #endregion

        #region Data Binding
        private ObservableCollection<GetPersonAuth_MasterResult> __PersonData;
        public ObservableCollection<GetPersonAuth_MasterResult> PersonData {
            get { return __PersonData; }
            set { this.SetValue(ref __PersonData, value); }
        }

        private ObservableCollection<Option> _personRoleLst;
        public ObservableCollection<Option> PersonRoleLst {
            get { return this._personRoleLst; }
            set {
                Set(() => PersonRoleLst, ref _personRoleLst, value);
                RaisePropertyChanged("PersonRoleLst");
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

        private bool __isClientSettingInfo;
        public bool IsClientSettingInfo {
            get { return __isClientSettingInfo; }
            set {
                Set(() => IsClientSettingInfo, ref __isClientSettingInfo, value);
                RaisePropertyChanged("IsClientSettingInfo");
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

        char CurrentLineGrp {
            get { return Convert.ToChar(string.IsNullOrEmpty(LoginInfo.wLineGrp) ? " " : LoginInfo.wLineGrp); }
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

        #region Function
        public PersonLstViewModel(IMasterRepository pRepository) {
            _repository = pRepository;
        }

        private async void LoadPersonAuthData() {
            try {
                this.IsBusy = true;

                GetPersonRt rt = new GetPersonRt() {
                    pAgentCodeIn = __agentCodeInKey,
                    pCName = __cNameKey,
                    pEName = __eNameKey,
                    pEnglishPinyin = __englishPinyinKey,
                    pIDNo = __idNoKey,
                    pRole = __roleKey,
                    pStatus = __statusKey,
                    pSort = SortedCustomQueryColumn,
                    bPageSize = _UcPagerVM.PageSize,
                    bPageNum = _UcPagerVM.PageNum,
                    pLangCd = LoginInfo.wUsrSysLang,
                    pwIsCompanyAgentCode = false,
                    bIp = LoginInfo.wCurrentIp
                };
                var result = await _repository.GetPeronAuthAsync(rt);
                if (result.msg == "OK") {
                    if (result.wRecordCount > 0) {
                        IEnumerable<GetPersonAuth_MasterResult> list = result.wLst;
                        string _sort = _UcPagerVM.SortParam ?? "";
                        if (!string.IsNullOrEmpty(_sort)) {
                            if (_sort.IndexOf("|wAgentCodeIn_DESC|") == 0) {//wAgentCodeIn
                                list = list.OrderByDescending(s => s.wAgentCodeIn);
                            } else if (_sort.IndexOf("|wAgentCodeIn|") == 0) {
                                list = list.OrderBy(s => s.wAgentCodeIn);
                            } else if (_sort.IndexOf("|wCName_DESC|") == 0) {//wCName
                                list = list.OrderByDescending(s => s.wCName);
                            } else if (_sort.IndexOf("|wCName|") == 0) {
                                list = list.OrderBy(s => s.wCName);
                            } else if (_sort.IndexOf("|wEName_DESC|") == 0) { //wEName
                                list = list.OrderByDescending(s => s.wEName);
                            } else if (_sort.IndexOf("|wEName|") == 0) {
                                list = list.OrderBy(s => s.wEName);
                            } else if (_sort.IndexOf("|wRole_DESC|") == 0) {//wRole
                                list = list.OrderByDescending(s => s.wRole);
                            } else if (_sort.IndexOf("|wRole|") == 0) {
                                list = list.OrderBy(s => s.wRole);
                            } else if (_sort.IndexOf("|wStatus_DESC|") == 0) { //wStatus
                                list = list.OrderByDescending(s => s.wStatus);
                            } else if (_sort.IndexOf("|wStatus|") == 0) {
                                list = list.OrderBy(s => s.wStatus);
                            } else if (_sort.IndexOf("|wUpdByCName_DESC|") == 0) { //wUpdBy
                                list = list.OrderByDescending(s => s.wUpdByCName);
                            } else if (_sort.IndexOf("|wUpdByCName|") == 0) {
                                list = list.OrderBy(s => s.wUpdByCName);
                            }
                        }
                        PersonData = new ObservableCollection<GetPersonAuth_MasterResult>(list);
                        _UcPagerVM.RecordCount = PersonData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (__spvm != null) {
                            __spvm.ShowShortSearchPanel();
                        }
                    } else {
                        _UcPagerVM.RecordCount = 0;
                        if (PersonData != null)
                            PersonData.Clear();

                        _UcPagerVM.RecordCount = 0;
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + result.msg);
                }
            } catch (Exception e) {
                this.ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            } finally {
                this.IsBusy = false;
            }
        }

        private async void LoadPersonData() {
            IsBusy = true;
            try {

                GetPersonRt _rt = new GetPersonRt() {
                    pAgentCodeIn = __agentCodeInKey,
                    pCName = __cNameKey,
                    pEName = __eNameKey,
                    pEnglishPinyin = __englishPinyinKey,
                    pIDNo = __idNoKey,
                    pRole = __roleKey,
                    pStatus = __statusKey,
                    pSort = SortedCustomQueryColumn,
                    bPageSize = _UcPagerVM.PageSize,
                    bPageNum = _UcPagerVM.PageNum,
                    pLangCd = LoginInfo.wUsrSysLang,
                    pwIsCompanyAgentCode = false,
                    bIp = LoginInfo.wCurrentIp
                };
                GetPersonRp _u = await _repository.GetPersonAsync(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetPerson_MasterResult[] _lst = _u.wLst;
                        string _sort = _UcPagerVM.SortParam ?? "";
                        if (!string.IsNullOrEmpty(_sort)) {
                            if (_sort.IndexOf("|wAgentCodeIn_DESC|") == 0) {//wAgentCodeIn
                                _lst = _lst.OrderByDescending(s => s.wAgentCodeIn).ToArray();
                            } else if (_sort.IndexOf("|wAgentCodeIn|") == 0) {
                                _lst = _lst.OrderBy(s => s.wAgentCodeIn).ToArray();
                            } else if (_sort.IndexOf("|wCName_DESC|") == 0) {//wCName
                                _lst = _lst.OrderByDescending(s => s.wCName).ToArray();
                            } else if (_sort.IndexOf("|wCName|") == 0) {
                                _lst = _lst.OrderBy(s => s.wCName).ToArray();
                            } else if (_sort.IndexOf("|wEName_DESC|") == 0) { //wEName
                                _lst = _lst.OrderByDescending(s => s.wEName).ToArray();
                            } else if (_sort.IndexOf("|wEName|") == 0) {
                                _lst = _lst.OrderBy(s => s.wEName).ToArray();
                            } else if (_sort.IndexOf("|wRole_DESC|") == 0) {//wRole
                                _lst = _lst.OrderByDescending(s => s.wRole).ToArray();
                            } else if (_sort.IndexOf("|wRole|") == 0) {
                                _lst = _lst.OrderBy(s => s.wRole).ToArray();
                            } else if (_sort.IndexOf("|wStatus_DESC|") == 0) { //wStatus
                                _lst = _lst.OrderByDescending(s => s.wStatus).ToArray();
                            } else if (_sort.IndexOf("|wStatus|") == 0) {
                                _lst = _lst.OrderBy(s => s.wStatus).ToArray();
                            } else if (_sort.IndexOf("|wUpdByCName_DESC|") == 0) { //wUpdBy
                                _lst = _lst.OrderByDescending(s => s.wUpdByCName).ToArray();
                            } else if (_sort.IndexOf("|wUpdByCName|") == 0) {
                                _lst = _lst.OrderBy(s => s.wUpdByCName).ToArray();
                            }
                        }
                        //PersonData = new ObservableCollection<GetPersonResult>(_lst);
                        _UcPagerVM.RecordCount = PersonData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (__spvm != null) {
                            __spvm.ShowShortSearchPanel();
                        }
                    } else {
                        _UcPagerVM.RecordCount = 0;
                        if (PersonData != null)
                            PersonData.Clear();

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

        private void LoadPersonRoleData() {
            IsBusy = true;
            try {
                PersonRoleLst = Helper.Utils.GetLookupList("PERSON_ROLE");
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadStatus() {
            IsBusy = true;
            try {
                StatusLst = Helper.Utils.GetLookupList("COMMON_STATUS", false);
                StatusLst.Insert(0, new Option { Title = string.Empty, Key = " " });

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        public override void Preload() {

            if (ParamIn.bFunctionCd == "SETTINGS") {
                IsClientSettingInfo = true;
            } else {
                IsClientSettingInfo = false;
            }
            //Set_CommandEnable(CommandLst.SearchCommand, true);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            //Set_CommandEnable(CommandLst.AddCommand, true);
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.SaveCommand, false);

            #region Custom Query
            CustomQueryData.VisibleColumn = new Option();
            CustomQueryData.VisibleColumn.PropertyChanged -= OnUcList3VMItemPropertyChanged;
            CustomQueryData.VisibleColumn.PropertyChanged += OnUcList3VMItemPropertyChanged;
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, __spvm, LoginInfo.wUsrSysLang, typeof(GetPersonAuth_MasterResult));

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

            Run_Base_Command(CommandLst.SearchCommand);
            //LoadPersonAuthData();
            base.Preload();
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.PERSONLST;
            ModuleTitle = "PERSONLST";
            TitleName = Lang.typePERSONLST_Core;
            IsClientSettingInfo = true;
            base.Set_ViewModel();
        }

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
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PersonLstViewModel>(TypeKey);
            /**************************************************************/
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
                CustomQueryData.StartLoadingCustomQueryView(false, FunctionCd, __spvm, LoginInfo.wUsrSysLang, typeof(GetPersonAuth_MasterResult), "", 0, (sender as Option).Key);
                if ((sender as Option).Key != "")
                    AddPropertyChangedForColumnCheckBox();

                SortedCustomQueryColumn = CustomQueryData.SortedColumn;
                SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
                SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

                GetFilterResult(false);
                _UcPagerVM.PageNum = 1;
                //LoadPersonAuthData(); This command is run inside UcPagerVM property changed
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
                foreach (Option _item in __spvm.UcList3VM.ItemList.ToList()) {
                    _item.PropertyChanged -= OnUcList3VMItemPropertyChanged;
                    _item.PropertyChanged += OnUcList3VMItemPropertyChanged;
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        /// <summary>
        /// Event OnUcList3VMItemPropertyChanged will listen to all column check boxes
        /// It will also be useful when initialize the column check boxes list
        /// </summary>
        /// <param name="sender"></param>
        /// <param name="e"></param>
        private void OnUcList3VMItemPropertyChanged(object sender, PropertyChangedEventArgs e) {
            try {
                VisibleCustomColumn = null;
                VisibleCustomColumn = sender as Option;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }
        #endregion

        private void GetFilterResult(bool pIsInit) {
            __statusKey = null;
            __agentCodeInKey = null;
            __cNameKey = null;
            __eNameKey = null;
            __englishPinyinKey = null;
            __idNoKey = null;
            __roleKey = null;

            if (!pIsInit) {
                __agentCodeInKey = __spvm.UcAgentCodeVM.wAgentCodeIn;
                __cNameKey = __spvm.wText1;
                __eNameKey = __spvm.wText2;
                __englishPinyinKey = __spvm.wText3;
                __idNoKey = __spvm.wText4;
                __roleKey = __spvm.UcList1VM.Key;
                __statusKey = char.Parse(__spvm.UcList2VM.Key);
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

                    LoadPersonRoleData();
                    LoadStatus();

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pAgentCodeIn",
                            pControl = SearchControl.AgentCode,
                            pSeq = 1,
                            pVisibility = true,
                            pAgentCode_Text = Lang.txtQueryAgentCode_DisplayInPerson
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pCName",
                            pControl = SearchControl.Text1,
                            pSeq = 2,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pText_Text = Lang.txtQueryCName
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pEName",
                            pControl = SearchControl.Text2,
                            pSeq = 3,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pText_Text = Lang.txtQueryEName
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pEnglishPinyin",
                            pControl = SearchControl.Text3,
                            pSeq = 4,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pText_Text = Lang.txtQueryEnglishPinyinInDoc
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pIDNo",
                            pControl = SearchControl.Text4,
                            pSeq = 5,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pText_Text = Lang.txtQueryIDNoInDoc
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.UcList1,
                            pSeq = 6,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemListName = Lang.wRole,
                            pUcList_ItemList = PersonRoleLst.ToList(),
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pStatus",
                            pControl = SearchControl.UcList2,
                            pUcList_ItemListName = Lang.txtQueryStatus,
                            pVisibility = true,
                            pSeq = 7,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = StatusLst.ToList(),
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    // Assign ItemList later in Preload()
                    // Name must be CustomQueryView
                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "CustomQueryView",
                            pControl = SearchControl.UcList3,
                            pUcList_ItemListName = Lang.txtVisibleColumn,
                            pVisibility = true,
                            pSeq = 8,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = new List<Option>(),
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Multiple,
                            pUcList_ShowType = UcListShowType.CheckBox
                        });

                    __spvm.UcAgentCodeVM.IsPopup = false;
                    __spvm.UcAgentCodeVM.IsShowAgentRemark = false;

                }

                return __spvm;
            }
        }

        private UcPagerViewModel _UcPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    _UcPagerVM.PageNum = 1;
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }

        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    LoadPersonAuthData();
                    break;
            }
        }
        #endregion
    }

}
