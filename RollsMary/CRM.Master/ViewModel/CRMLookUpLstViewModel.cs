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

    public class CRMLookUpLstViewModel : ViewModelBase {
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
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CRMLookUpLstViewModel>(TypeKey);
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
                    //_UcPagerVM.PageSize = 999;
                    _UcPagerVM.PageNum = 1;
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }

        public CRMLookUpLstViewModel(IMasterRepository pRepository) {
            _repository = pRepository;
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.CRMLOOKUPLST;
            ModuleTitle = "CRMLOOKUPLST";
            TitleName = Lang.typeCRMLOOKUPLST_Core;
            base.Set_ViewModel();

        }
        public override void Preload() {
            //Set_CommandEnable(CommandLst.SearchCommand, true);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            //Set_CommandEnable(CommandLst.AddCommand, true);
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.SaveCommand, false);
            //LoadLookUpData();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        #region Command

        #region ResetCommand
        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.Reset();
            }
            __key1 = "";
            __txt2 = "";
            __txt3 = "";
            __statusKey2 = " ";
            LoadLookUpData();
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
            SearchStr_Org = __spvm.GetSearchStr();
            __key1 = __spvm.UcList1VM.Key;
            __txt2 = __spvm.wText2;
            __txt3 = __spvm.wText3;
            __statusKey2 = __spvm.UcList2VM.Key;
            _UcPagerVM.PageNum = 1;
            //LoadLookUpData(); This command is run inside __UcPagerVM Property Changed.
            base.Run_SearchCommand();
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bData = LookUpData, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.CRMLOOKUPDTL };

            CreatePopup(typeof(CRMLookUpDtlView), "", _param, true, ActionType.UPDATE);

            Run_Base_Command(CommandLst.SearchCommand);
        }

        #endregion

        #region EditLookUpCommand
        private ICommand _editLookUp;
        public ICommand editLookUp {
            get {
                if (_editLookUp == null) {
                    _editLookUp = new RelayCommand<object>((param) => EditLookUp(param));
                }
                return _editLookUp;
            }
        }
        private void EditLookUp(object pRecord) {
            GetLookUpResult result = pRecord as GetLookUpResult;

            ModelBase _param = new ModelBase() { /*bRowID = result.RowID*/ bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.CRMLOOKUPDTL };

            CreatePopup(typeof(CRMLookUpDtlView), "", _param, true, ActionType.UPDATE);
            LoadLookUpData();
        }
        #endregion

        #region RemoveLookUpCommand
        private ICommand _removLookUp;
        public ICommand removeLookUp {
            get {
                if (_removLookUp == null)
                    _removLookUp = new RelayCommand<object>((param) => RemovLookUp(param));
                return _removLookUp;
            }
        }

        private void RemovLookUp(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
            }

        }
        #endregion

        private void OnDeleteData(GetLookUpResult pRecord) {
            IsBusy = true;
            try {
                GetLookUpResult result = pRecord;
                List<SetLookUpResult> list = new List<SetLookUpResult>();
                list.Add(
                    new SetLookUpResult {
                        //RowID = result.RowID,
                        wCode = result.wCode,
                        wParentCode = result.wParentCode,
                        wLangCd = result.wLangCd,
                        wTitle = result.wTitle,
                        wDescr = result.wDescr,
                        wType = result.wType,
                        wSeqNo = result.wSeqNo,
                        wStatus = 'A',
                        wCanEdit = result.wCanEdit,
                        wCanSelect = result.wCanSelect,
                        wUpdBy = base.UpdateUserRid ?? 0
                    });
                SetLookUpRt rt = new SetLookUpRt();
                rt.bIp = LoginInfo.wCurrentIp;
                rt.pLst = list.ToArray();
                rt.bActionType = 'D';
                _repository.SetLookUp(rt, ActionType.DELETE);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Lookup Delete", ex.Message));
            } finally {
                IsBusy = false;
            }
            LoadLookUpData();
        }

        #region ProcessAction
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteData(pParam.bData as GetLookUpResult);
        }
        #endregion

        #endregion

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
                RaisePropertyChanged("StatusLst");
            }
        }

        private ObservableCollection<Option> _wtypeLst;
        public ObservableCollection<Option> WTypeLst {
            get { return this._wtypeLst; }
            set {
                Set(() => WTypeLst, ref _wtypeLst, value);
                RaisePropertyChanged("WTypeLst");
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



        private ObservableCollection<GetLookUpResult> __LookUpData;
        public ObservableCollection<GetLookUpResult> LookUpData {
            get { return __LookUpData; }
            set { Set(() => LookUpData, ref __LookUpData, value); }
        }

        #region Function

        private string __key1 = "";
        private string __txt2 = "";
        private string __txt3 = "";
        private string __statusKey2 = " ";

        private async void LoadLookUpData() {

            IsBusy = true;
            try {
                GetLookUpRt _rt = new GetLookUpRt() {
                    pwType = string.IsNullOrEmpty(__key1) || __key1 == "0" ? "" : __key1,
                    pwCode = string.IsNullOrEmpty(__txt2) ? "" : __txt2,
                    pwTitle = string.IsNullOrEmpty(__txt3) ? "" : __txt3,
                    pStatus = string.IsNullOrWhiteSpace(__statusKey2) ? ' ' : __statusKey2.ToCharArray()[0],
                    bPageNum = _UcPagerVM.PageNum,
                    bPageSize = _UcPagerVM.PageSize,
                    bLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };
                GetLookUpRp _u = await _repository.GetLookUpAsync(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetLookUpResult[] _lst = _u.wLst;
                        string _sort = _UcPagerVM.SortParam ?? "";
                        if (!string.IsNullOrEmpty(_sort)) {
                            if (_sort.IndexOf("|wType_DESC|") == 0) {//wCode
                                _lst = _lst.OrderByDescending(s => s.wType).ToArray();
                            } else if (_sort.IndexOf("|wType|") == 0) {
                                _lst = _lst.OrderBy(s => s.wType).ToArray();
                            } else if (_sort.IndexOf("|wCode_DESC|") == 0) {//wName
                                _lst = _lst.OrderByDescending(s => s.wCode).ToArray();
                            } else if (_sort.IndexOf("|wCode|") == 0) {
                                _lst = _lst.OrderBy(s => s.wCode).ToArray();
                            } else if (_sort.IndexOf("|wParentCode_DESC|") == 0) { //wExpenseCategory
                                _lst = _lst.OrderByDescending(s => s.wParentCode).ToArray();
                            } else if (_sort.IndexOf("|wParentCode|") == 0) {
                                _lst = _lst.OrderBy(s => s.wParentCode).ToArray();
                            } else if (_sort.IndexOf("|wLangCd_DESC|") == 0) {//wGiftType
                                _lst = _lst.OrderByDescending(s => s.wLangCd).ToArray();
                            } else if (_sort.IndexOf("|wLangCd|") == 0) {
                                _lst = _lst.OrderBy(s => s.wLangCd).ToArray();
                            } else if (_sort.IndexOf("|wSeqNo_DESC|") == 0) { //wGiftSubtype
                                _lst = _lst.OrderByDescending(s => s.wSeqNo).ToArray();
                            } else if (_sort.IndexOf("|wSeqNo|") == 0) {
                                _lst = _lst.OrderBy(s => s.wSeqNo).ToArray();
                            } else if (_sort.IndexOf("|wTitle_DESC|") == 0) { //wStatus
                                _lst = _lst.OrderByDescending(s => s.wTitle).ToArray();
                            } else if (_sort.IndexOf("|wTitle|") == 0) {
                                _lst = _lst.OrderBy(s => s.wTitle).ToArray();
                            } else if (_sort.IndexOf("|wStatus_DESC|") == 0) { //wStatus
                                _lst = _lst.OrderByDescending(s => s.wStatus).ToArray();
                            } else if (_sort.IndexOf("|wStatus|") == 0) {
                                _lst = _lst.OrderBy(s => s.wStatus).ToArray();
                            } else if (_sort.IndexOf("|wUpdByCName_DESC|") == 0) { //wStatus
                                _lst = _lst.OrderByDescending(s => s.wUpdByCName).ToArray();
                            } else if (_sort.IndexOf("|wUpdByCName|") == 0) {
                                _lst = _lst.OrderBy(s => s.wUpdByCName).ToArray();
                            }

                        }
                        LookUpData = new ObservableCollection<GetLookUpResult>(_lst);
                        _UcPagerVM.RecordCount = LookUpData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (__spvm != null) {
                            __spvm.ShowShortSearchPanel();
                        }
                    } else {
                        _UcPagerVM.RecordCount = 0;
                        if (LookUpData != null)
                            LookUpData.Clear();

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

        private void LoadWTypeData() {
            IsBusy = true;
            try {
                ObservableCollection<Option> wTypeList = new ObservableCollection<Option>();
                GetLookupTypeRp _u = _repository.GetLookupType();
                wTypeList.Add(new Option { Title = string.Empty, Key = "" });

                if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                    foreach (GetLookupTypeResult result in _u.wLst)
                        wTypeList.Add(new Option { Title = result.wType, Key = result.wType.ToString() });
                }
                WTypeLst = wTypeList;
                StatusLst = Helper.Utils.GetLookupList("COMMON_STATUS");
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
                    LoadWTypeData();

                    __spvm.SearchPanelModel.Add(
                      new SearchPanelModel {
                          pControl = SearchControl.UcList1,
                          pUcList_ItemListName = Lang.wType,
                          pVisibility = true,
                          pSeq = 1,
                          pParentPanel = ParentPanel.NormalPanel,
                          pUcList_ItemList = WTypeLst.ToList(),
                          pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                          pUcList_ShowType = UcListShowType.ComboBox
                      });

                    __spvm.SearchPanelModel.Add(
                     new SearchPanelModel {
                         pControl = SearchControl.Text2,
                         pSeq = 2,
                         pVisibility = true,
                         pParentPanel = ParentPanel.NormalPanel,
                         pText_Text = Lang.wCode

                     });

                    __spvm.SearchPanelModel.Add(
                      new SearchPanelModel {
                          pControl = SearchControl.Text3,
                          pSeq = 3,
                          pVisibility = true,
                          pParentPanel = ParentPanel.NormalPanel,
                          pText_Text = Lang.wTitle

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
                    if (SearchStr_Org != __spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadLookUpData();
                    }

                    break;
            }
        }

        #endregion
    }

}
