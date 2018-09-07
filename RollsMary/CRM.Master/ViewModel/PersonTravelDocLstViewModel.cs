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
    public class PersonTravelDocLstViewModel : ViewModelBase {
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
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PersonTravelDocLstViewModel>(TypeKey);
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
                    // _UcPagerVM.PageSize = 999;
                    _UcPagerVM.PageNum = 1;
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }

        public PersonTravelDocLstViewModel(IMasterRepository pRepository) {
            _repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.PERSONTRAVELDOCLST;
            ModuleTitle = "PERSONTRAVELDOCLST";
            TitleName = Lang.typePERSONTRAVELDOCLST_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            //Set_CommandEnable(CommandLst.SearchCommand, true);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            //Set_CommandEnable(CommandLst.AddCommand, true);
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.SaveCommand, false);
            LoadPersonTravelDocData();
            base.Preload();
        }

        #region Command

        #region ResetCommand
        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.Reset();
            }
            __key1 = "";
            __key2 = "";
            __txt1 = "";
            __statusKey3 = " ";

            LoadPersonTravelDocData();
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
            __key1 = __spvm.UcList1VM.Key;
            __key2 = __spvm.UcList2VM.Key;
            __txt1 = __spvm.wText1;
            __statusKey3 = __spvm.UcList3VM.Key;

            _UcPagerVM.PageNum = 1;
            //LoadPersonTravelDocData(); This command is run inside __UcPagerVM Property Changed.
            base.Run_SearchCommand();
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bData = PersonTravelDocData, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.PERSONTRAVELDOCDTL };

            CreatePopup(typeof(PersonTravelDocDtlView), "", _param, true, ActionType.UPDATE);

            LoadPersonTravelDocData();

            base.Run_AddCommand();
        }

        #endregion

        #region EditPersonTravelDocCommand
        private ICommand _editPersonTravelDoc;
        public ICommand editPersonTravelDoc {
            get {
                if (_editPersonTravelDoc == null) {
                    _editPersonTravelDoc = new RelayCommand<object>((param) => EditPersonTravelDoc(param));
                }
                return _editPersonTravelDoc;
            }
        }
        private void EditPersonTravelDoc(object pRecord) {
            GetPersonTravelDoc_MasterResult result = pRecord as GetPersonTravelDoc_MasterResult;

            ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.PERSONTRAVELDOCDTL };

            CreatePopup(typeof(PersonTravelDocDtlView), "", _param, true, ActionType.UPDATE);
            LoadPersonTravelDocData();
        }
        #endregion

        #region RemovePersonTravelDocCommand
        private ICommand _removePersonTravelDoc;
        public ICommand removePersonTravelDoc {
            get {
                if (_removePersonTravelDoc == null)
                    _removePersonTravelDoc = new RelayCommand<object>((param) => RemovePersonTravelDoc(param));
                return _removePersonTravelDoc;
            }
        }

        private void RemovePersonTravelDoc(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
            }
        }
        #endregion

        private void OnDeleteData(GetPersonTravelDoc_MasterResult pRecord) {
            IsBusy = true;
            try {
                GetPersonTravelDoc_MasterResult result = pRecord;
                List<SetPersonTravelDocResult> list = new List<SetPersonTravelDocResult>();
                list.Add(
                    new SetPersonTravelDocResult {
                        RowID = result.RowID,
                        wStatus = 'A',
                        wUpdBy = base.UpdateUserRid ?? 0
                    });
                SetPersonTravelDocRt rt = new SetPersonTravelDocRt();
                rt.pLst = list.ToArray();
                rt.bActionType = 'D';
                rt.bIp = LoginInfo.wCurrentIp;
                _repository.SetPersonTravelDoc(rt, ActionType.DELETE);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "PersonTravelDoc Delete", ex.Message));
            } finally {
                IsBusy = false;
            }

            LoadPersonTravelDocData();
        }


        #region ProcessAction
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteData(pParam.bData as GetPersonTravelDoc_MasterResult);
        }
        #endregion

        #endregion

        private ObservableCollection<Option> _idTypeLst;
        public ObservableCollection<Option> IdTypeLst {
            get { return this._idTypeLst; }
            set {
                Set(() => IdTypeLst, ref _idTypeLst, value);
                RaisePropertyChanged("IdTypeLst");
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
        private ObservableCollection<Option> _personLst;
        public ObservableCollection<Option> PersonLst {
            get { return this._personLst; }
            set {
                Set(() => PersonLst, ref _personLst, value);
                RaisePropertyChanged("PersonLst");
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
        private ObservableCollection<GetPersonTravelDoc_MasterResult> __PersonTravelDocData;
        public ObservableCollection<GetPersonTravelDoc_MasterResult> PersonTravelDocData {
            get { return __PersonTravelDocData; }
            set { Set(() => PersonTravelDocData, ref __PersonTravelDocData, value); }
        }

        #endregion


        char CurrentLineGrp {
            get { return Convert.ToChar(string.IsNullOrEmpty(LoginInfo.wLineGrp) ? " " : LoginInfo.wLineGrp); }
        }


        #region Function
        private string __key1 = "";
        private string __key2 = "";
        private string __txt1 = "";
        private string __statusKey3 = " ";


        private async void LoadPersonTravelDocData() {

            IsBusy = true;
            try {

                GetPersonTravelDocRt _rt = new GetPersonTravelDocRt() {
                    pCName = string.IsNullOrEmpty(__key1) || __key1 == "0" ? "" : __key1,
                    pIDType = string.IsNullOrEmpty(__key2) || __key2 == "0" ? "" : __key2,
                    pIDNo = string.IsNullOrEmpty(__txt1) ? "" : __txt1,
                    pStatus = string.IsNullOrWhiteSpace(__statusKey3) ? ' ' : __statusKey3.ToCharArray()[0],
                    pwLangCd = LoginInfo.wUsrSysLang,
                    bPageNum = _UcPagerVM.PageNum,
                    bPageSize = _UcPagerVM.PageSize,
                    bIp = LoginInfo.wCurrentIp
                };
                GetPersonTravelDocRp _u = await _repository.GetPersonTravelDocAsync(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetPersonTravelDoc_MasterResult[] _lst = _u.wLst;
                        string _sort = _UcPagerVM.SortParam ?? "";
                        if (!string.IsNullOrEmpty(_sort)) {
                            if (_sort.IndexOf("|wCName_DESC|") == 0) {//wCName
                                _lst = _lst.OrderByDescending(s => s.wCName).ToArray();
                            } else if (_sort.IndexOf("|wCName|") == 0) {
                                _lst = _lst.OrderBy(s => s.wCName).ToArray();
                            } else if (_sort.IndexOf("|wIDType_DESC|") == 0) {//wIDType
                                _lst = _lst.OrderByDescending(s => s.wIDType).ToArray();
                            } else if (_sort.IndexOf("|wIDType|") == 0) {
                                _lst = _lst.OrderBy(s => s.wIDType).ToArray();
                            } else if (_sort.IndexOf("|wIDNo_DESC|") == 0) { //wIDNo
                                _lst = _lst.OrderByDescending(s => s.wIDNo).ToArray();
                            } else if (_sort.IndexOf("|wIDNo|") == 0) {
                                _lst = _lst.OrderBy(s => s.wIDNo).ToArray();
                            } else if (_sort.IndexOf("|wIssueAt_DESC|") == 0) {//wIssueAt
                                _lst = _lst.OrderByDescending(s => s.wIssueAt).ToArray();
                            } else if (_sort.IndexOf("|wIssueAt|") == 0) {
                                _lst = _lst.OrderBy(s => s.wIssueAt).ToArray();
                            } else if (_sort.IndexOf("|wExpiryDate_DESC|") == 0) { //wExpiryDate
                                _lst = _lst.OrderByDescending(s => s.wExpiryDate).ToArray();
                            } else if (_sort.IndexOf("|wExpiryDate|") == 0) {
                                _lst = _lst.OrderBy(s => s.wExpiryDate).ToArray();
                            } else if (_sort.IndexOf("|wRemark_DESC|") == 0) { //wRemark
                                _lst = _lst.OrderByDescending(s => s.wRemark).ToArray();
                            } else if (_sort.IndexOf("|wRemark|") == 0) {
                                _lst = _lst.OrderBy(s => s.wRemark).ToArray();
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
                        PersonTravelDocData = new ObservableCollection<GetPersonTravelDoc_MasterResult>(_lst);
                        _UcPagerVM.RecordCount = PersonTravelDocData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (__spvm != null) {
                            __spvm.ShowShortSearchPanel();
                        }
                    } else {
                        _UcPagerVM.RecordCount = 0;
                        if (PersonTravelDocData != null)
                            PersonTravelDocData.Clear();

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

        #endregion

        private void LoadData() {
            IsBusy = true;
            try {
                IdTypeLst = Helper.Utils.GetLookupList("ID_TYPE");
                StatusLst = Helper.Utils.GetLookupList("COMMON_STATUS");
                LoadPerson();
                //ObservableCollection<Option> PersonList = new ObservableCollection<Option>();
                //PersonLst = PersonList;                              
                //;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadPerson() {
            ObservableCollection<Option> personTravePersons = new ObservableCollection<Option>();
            // string test = "";
            var temp = new GetPersonRt {
                pAgentCodeIn = null,
                pCName = null,
                pRole = null,
                pStatus = null,
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            GetPersonRp personLst = _repository.GetPerson(temp);
            personTravePersons.Add(new Option { Title = string.Empty, Key = " " });
            if (personLst.msg.Equals("OK") && personLst.wRecordCount > 0) {
                foreach (GetPerson_MasterResult result in personLst.wLst)
                    personTravePersons.Add(new Option { Title = result.wCName, Key = result.RowID.ToString() });
            }
            PersonLst = personTravePersons;
        }

        #region UC

        //Search Panel Binding
        private SearchPanelViewModel __spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__spvm == null) {
                    __spvm = new SearchPanelViewModel(this.FunctionCd);
                    __spvm.SearchPanelModel = new List<SearchPanelModel>();

                    LoadData();

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.UcList1,
                            pUcList_ItemListName = Lang.wPerson,
                            pVisibility = true,
                            pSeq = 1,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = PersonLst.ToList(),
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });


                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.UcList2,
                            pUcList_ItemListName = Lang.wPersonIdType,
                            pVisibility = true,
                            pSeq = 2,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = IdTypeLst.ToList(),
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.Text1,
                            pSeq = 3,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pText_Text = Lang.wIDNo

                        });
                    __spvm.SearchPanelModel.Add(
                    new SearchPanelModel {
                        pControl = SearchControl.UcList3,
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
                    LoadPersonTravelDocData();
                    break;
            }
        }

        #endregion
    }

}
