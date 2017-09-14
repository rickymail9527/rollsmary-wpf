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
    public class PersonLstViewModel : MvvmObserver {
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

        #region private properties
        private IMasterRepository _repository;
        #endregion private properties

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

        public PersonLstViewModel(IMasterRepository pRepository) {
            _repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.PERSONLST;
            ModuleTitle = "PERSONLST";
            TitleName = Lang.typePERSONLST_Core;
            IsClientSettingInfo = true;
            base.Set_ViewModel();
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
            LoadPersonAuthData();
            base.Preload();
        }

        #region Command

        #region ResetCommand
        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.Reset();
            }
            __txt1 = "";
            __agentCodeIn = "";
            __txt2 = "";
            __key1 = "";
            __statusKey2 = " ";

            LoadPersonAuthData();
            base.Run_ResetCommand();
        }
        #endregion

        #region SearchCommand
        public override bool Before_SearchCommand() {
            //SearchStr = __spvm.GetSearchStr();
            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr = __spvm.GetSearchStr();
            __agentCodeIn = __spvm.UcAgentCodeVM.wAgentCodeIn;
            __txt2 = __spvm.wText1;
            __key1 = __spvm.UcList1VM.Key;
            __statusKey2 = __spvm.UcList2VM.Key;
            LoadPersonAuthData();
            base.Run_SearchCommand();
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bData = PersonData, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.PERSONDTL };

            if (IsClientSettingInfo)
                _param.bPageActionType = "ClientSettingPageGridList";

            CreatePopup(typeof(PersonDtlView), "", _param, true, ActionType.UPDATE);
            LoadPersonAuthData();
            base.Run_AddCommand();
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

        private bool _IsReturnBusy = false;
        public bool IsReturnBusy {
            get { return _IsReturnBusy; }
            set { Set(() => IsReturnBusy, ref _IsReturnBusy, value); }
        }

        private bool __isClientSettingInfo;
        public bool IsClientSettingInfo {
            get { return __isClientSettingInfo; }
            set {
                Set(() => IsClientSettingInfo, ref __isClientSettingInfo, value);
                RaisePropertyChanged("IsClientSettingInfo");
            }
        }

        public bool IsChinese {
            get { return SysInfo.LANGUAGE.Equals("CHN_T"); }
        }

        #region Data Binding
        private ObservableCollection<GetPersonAuth_MasterResult> __PersonData;
        public ObservableCollection<GetPersonAuth_MasterResult> PersonData {
            get { return __PersonData; }
            set { this.SetValue(ref __PersonData, value); }
        }

        #endregion

        char CurrentLineGrp {
            get { return Convert.ToChar(string.IsNullOrEmpty(LoginInfo.wLineGrp) ? " " : LoginInfo.wLineGrp); }
        }

        #region Function
        private string __txt1 = "";
        private string __agentCodeIn = "";
        private string __txt2 = "";
        private string __key1 = "";
        private string __statusKey2 = " ";

        private async void LoadPersonData() {
            IsBusy = true;
            try {

                GetPersonRt _rt = new GetPersonRt() {
                    pwAgentCodeIn = __agentCodeIn,
                    pwAgentCode = string.IsNullOrEmpty(__txt1) ? "" : __txt1,
                    pwCName = string.IsNullOrEmpty(__txt2) ? "" : __txt2,
                    pwRole = string.IsNullOrEmpty(__key1) ? "" : __key1.Trim(),
                    pwStatus = string.IsNullOrWhiteSpace(__statusKey2) ? ' ' : __statusKey2.ToCharArray()[0],
                    bPageSize = _UcPagerVM.PageSize,
                    bPageNum = _UcPagerVM.PageNum,
                    pwLangCd = LoginInfo.wUsrSysLang,
                    pwIsCompanyAgentCode = false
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

        private async void LoadPersonAuthData() {
            try {
                this.IsBusy = true;

                GetPersonRt rt = new GetPersonRt() {
                    pwAgentCodeIn = __agentCodeIn,
                    pwAgentCode = string.IsNullOrEmpty(__txt1) ? "" : __txt1,
                    pwCName = string.IsNullOrEmpty(__txt2) ? "" : __txt2,
                    pwRole = string.IsNullOrEmpty(__key1) ? "" : __key1.Trim(),
                    pwStatus = string.IsNullOrWhiteSpace(__statusKey2) ? ' ' : __statusKey2.ToCharArray()[0],
                    bPageSize = _UcPagerVM.PageSize,
                    bPageNum = _UcPagerVM.PageNum,
                    pwLangCd = LoginInfo.wUsrSysLang,
                    pwIsCompanyAgentCode = false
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

        #endregion


        #region UC

        //Search Panel Binding
        private SearchPanelViewModel __spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__spvm == null) {
                    __spvm = new SearchPanelViewModel(this.FunctionCd);
                    __spvm.SearchPanelModel = new List<SearchPanelModel>();
                    __spvm.wTextMinWidth = 120;
                    LoadPersonRoleData();
                    LoadStatus();
                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.AgentCode,
                            _pAgentCode_Text = Lang.wAccount,
                            pSeq = 1,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                        });

                    __spvm.UcAgentCodeVM.wAgentCodeMinWidth = 120;

                    __spvm.SearchPanelModel.Add(
                   new SearchPanelModel {
                       pControl = SearchControl.Text1,
                       pSeq = 2,
                       pVisibility = true,
                       pParentPanel = ParentPanel.NormalPanel,
                       pText_Text = Lang.wCName

                   });

                    __spvm.SearchPanelModel.Add(
                       new SearchPanelModel {
                           pControl = SearchControl.UcList1,
                           pSeq = 3,
                           pVisibility = true,
                           pParentPanel = ParentPanel.NormalPanel,
                           pUcList_ItemListName = Lang.wRole,
                           pUcList_ItemList = PersonRoleLst.ToList(),
                           pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                           pUcList_ShowType = UcListShowType.ComboBox

                       });

                    __spvm.UcList1VM.wTextMinWidth = 120;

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
                    __spvm.UcList2VM.wTextMinWidth = 120;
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
                    LoadPersonAuthData();
                    break;
            }
        }
      
        #endregion
    }

}
