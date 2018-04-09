using CRM.Agent.AgentService;
using CRM.Agent.Service;
using CRM.Agent.View;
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

namespace CRM.Agent.ViewModel {
    internal class AlterationOfShareLstViewModel : ViewModelBase {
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
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<AlterationOfShareLstViewModel>(TypeKey);
            /***************************************************************/
        }
        #region private properties        
        private IAgentRepository __repository;
        #endregion private properties

        private UcPagerViewModel __UcPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__UcPagerVM == null) {
                    __UcPagerVM = new UcPagerViewModel();
                    __UcPagerVM.PageSize = 999;
                    __UcPagerVM.PageNum = 1;
                    __UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return __UcPagerVM;
            }
        }

        public AlterationOfShareLstViewModel(IAgentRepository pRepository) {
            __repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.ALTERATIONOFSHARELST;
            ModuleTitle = "ALTERATIONOFSHARELST";
            TitleName = Lang.typeALTERATIONOFSHARELST_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            //Set_CommandEnable(CommandLst.SearchCommand, true);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            //Set_CommandEnable(CommandLst.AddCommand, true);
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.SaveCommand, false);
            Run_Base_Command(CommandLst.SearchCommand);
            //LoadAlterationOfShareData();
            base.Preload();
        }

        #region Command

        #region ResetCommand
        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.Reset();
            }
            LoadAlterationOfShareData();
            //Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }
        #endregion

        #region SearchCommand
        public override bool Before_SearchCommand() {
            SearchStr = __spvm.GetSearchStr();
            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr_Org = __spvm.GetSearchStr();
            LoadAlterationOfShareData();
            base.Run_SearchCommand();
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bData = AlterationOfShareResult, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.ALTERATIONOFSHAREDTL };
            CreatePopup(typeof(AlterationOfShareDtlView), "", _param, true, ActionType.UPDATE);
            Run_Base_Command(CommandLst.SearchCommand);
        }

        #endregion

        #region Command

        #region EditAlterationOfShare
        private ICommand __editAlterationOfShare;
        public ICommand editAlterationOfShare {
            get {
                if (__editAlterationOfShare == null) {
                    __editAlterationOfShare = new RelayCommand<object>((param) => EditAlterationOfShare(param));
                }
                return __editAlterationOfShare;
            }
        }

        private void EditAlterationOfShare(object pRecord) {

            GetAlterationOfShareResult _result = pRecord as GetAlterationOfShareResult;
            ModelBase _param = new ModelBase() { bRowID = _result.RowID, bData = _result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.ALTERATIONOFSHAREDTL };
            CreatePopup(typeof(AlterationOfShareDtlView), "", _param, true, ActionType.UPDATE);
            LoadAlterationOfShareData();
        }
        #endregion

        #region RemoveAlterationOfShare
        private ICommand __removeAlterationOfShare;
        public ICommand removeAlterationOfShare {
            get {
                if (__removeAlterationOfShare == null)
                    __removeAlterationOfShare = new RelayCommand<object>((param) => RemoveAlterationOfShare(param));
                return __removeAlterationOfShare;
            }
        }

        private void RemoveAlterationOfShare(object pRecord) {

            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
            }
        }

        #endregion

        private void OnDeleteData(GetAlterationOfShareResult pRecord) {
            IsBusy = true;
            try {
                GetAlterationOfShareResult result = pRecord;
                List<SetAlterationOfShareResult> list = new List<SetAlterationOfShareResult>();
                list.Add(
                    new SetAlterationOfShareResult {
                        RowID = result.RowID,
                        wUpdBy = (long)LoginInfo.wUserRid,
                        wStatus = 'T',
                    });
                SetAlterationOfShareRt rt = new SetAlterationOfShareRt() { bIp = LoginInfo.wCurrentIp };
                rt.pLst = list.ToArray();
                rt.bActionType = 'D';
                __repository.SetAlterationOfShare(rt, ActionType.DELETE);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Alteration Of Share Delete", ex.Message));
            } finally {
                IsBusy = false;
            }

            LoadAlterationOfShareData();
        }


        #region ProcessAction
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteData(pParam.bData as GetAlterationOfShareResult);
        }
        #endregion

        #endregion

        #endregion

        private bool __isReturnBusy = false;
        public bool IsReturnBusy {
            get { return __isReturnBusy; }
            set { Set(() => IsReturnBusy, ref __isReturnBusy, value); }
        }

        #region Data Binding
        private ObservableCollection<GetAlterationOfShareResult> __AlterationOfShareResult;
        public ObservableCollection<GetAlterationOfShareResult> AlterationOfShareResult {
            get { return __AlterationOfShareResult; }
            set { Set(() => AlterationOfShareResult, ref __AlterationOfShareResult, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
                RaisePropertyChanged("StatusLst");
            }
        }

        #endregion

        #region Function
        private void LoadAlterationOfShareData() {
            IsBusy = true;
            try {
                GetAlterationOfShareRt _rt = new GetAlterationOfShareRt() {
                    pStatus = Convert.ToChar(string.IsNullOrEmpty(__spvm.UcList1VM.Key) ? "" : __spvm.UcList1VM.Key),
                    bPageNum = __UcPagerVM.PageNum,
                    bPageSize = __UcPagerVM.PageSize,
                    bLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };
                GetAlterationOfShareRp _u = __repository.GetAlterationOfShare(_rt);

                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetAlterationOfShareResult[] _lst = _u.wLst;
                        string _sort = __UcPagerVM.SortParam ?? "";
                        if (!string.IsNullOrEmpty(_sort)) {

                            if (_sort.IndexOf("|wDate_DESC|") == 0) {//wDate
                                _lst = _lst.OrderByDescending(s => s.wDate).ToArray();
                            } else if (_sort.IndexOf("|wDate|") == 0) {
                                _lst = _lst.OrderBy(s => s.wDate).ToArray();
                            }
                            if (_sort.IndexOf("|wCurrCode_DESC|") == 0) {//wCurrCode
                                _lst = _lst.OrderByDescending(s => s.wCurrCode).ToArray();
                            } else if (_sort.IndexOf("|wCurrCode|") == 0) {
                                _lst = _lst.OrderBy(s => s.wCurrCode).ToArray();
                            }
                            if (_sort.IndexOf("|wRegion_DESC|") == 0) {//wRegion
                                _lst = _lst.OrderByDescending(s => s.wRegion).ToArray();
                            } else if (_sort.IndexOf("|wRegion|") == 0) {
                                _lst = _lst.OrderBy(s => s.wRegion).ToArray();
                            }
                            if (_sort.IndexOf("|wAction_DESC|") == 0) {//wAction
                                _lst = _lst.OrderByDescending(s => s.wActionCode).ToArray();
                            } else if (_sort.IndexOf("|wActionCode|") == 0) {
                                _lst = _lst.OrderBy(s => s.wActionCode).ToArray();
                            }
                            if (_sort.IndexOf("|wNumberOfSharesChanged_DESC|") == 0) {//wNumberOfSharesChanged
                                _lst = _lst.OrderByDescending(s => s.wNumberOfSharesChanged).ToArray();
                            } else if (_sort.IndexOf("|wNumberOfSharesChanged|") == 0) {
                                _lst = _lst.OrderBy(s => s.wNumberOfSharesChanged).ToArray();
                            }
                            if (_sort.IndexOf("|wCurrentShares_DESC|") == 0) {//wCurrentShares
                                _lst = _lst.OrderByDescending(s => s.wCurrentShares).ToArray();
                            } else if (_sort.IndexOf("|wCurrentShares|") == 0) {
                                _lst = _lst.OrderBy(s => s.wCurrentShares).ToArray();
                            }
                            if (_sort.IndexOf("|wReasonOfAlteration_DESC|") == 0) {//Reason Of Alteration
                                _lst = _lst.OrderByDescending(s => s.wReasonOfAlteration).ToArray();
                            } else if (_sort.IndexOf("|wReasonOfAlteration|") == 0) {
                                _lst = _lst.OrderBy(s => s.wReasonOfAlteration).ToArray();
                            }
                            if (_sort.IndexOf("|wCrtBy_DESC|") == 0) {//wCrtBy
                                _lst = _lst.OrderByDescending(s => s.wCrtBy).ToArray();
                            } else if (_sort.IndexOf("|wCrtBy|") == 0) {
                                _lst = _lst.OrderBy(s => s.wCrtBy).ToArray();
                            }
                            if (_sort.IndexOf("|wUpdDt_DESC|") == 0) {//wCrtBy
                                _lst = _lst.OrderByDescending(s => s.wUpdDt).ToArray();
                            } else if (_sort.IndexOf("|wUpdDt|") == 0) {
                                _lst = _lst.OrderBy(s => s.wCrtBy).ToArray();
                            }
                        }
                        AlterationOfShareResult = new ObservableCollection<GetAlterationOfShareResult>(_lst);
                        __UcPagerVM.RecordCount = AlterationOfShareResult.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (__spvm != null) {
                            __spvm.ShowShortSearchPanel();
                        }
                    } else {
                        __UcPagerVM.RecordCount = 0;
                        if (AlterationOfShareResult != null)
                            AlterationOfShareResult.Clear();

                        __UcPagerVM.RecordCount = 0;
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

        #region UC

        //Search Panel Binding
        private SearchPanelViewModel __spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__spvm == null) {
                    __spvm = new SearchPanelViewModel(this.FunctionCd);
                    __spvm.SearchPanelModel = new List<SearchPanelModel>();

                    LoadStatus();
                    __spvm.SearchPanelModel.Add(
                       new SearchPanelModel {
                           pControl = SearchControl.UcList1,
                           pUcList_ItemListName = Lang.wStatus,
                           pVisibility = true,
                           pSeq = 1,
                           pParentPanel = ParentPanel.NormalPanel,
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

                        LoadAlterationOfShareData();
                    }
                    break;
            }
        }


        private void LoadStatus() {
            IsBusy = true;
            try {
                ObservableCollection<Option> _statusList = new ObservableCollection<Option>();
                _statusList.Add(new Option { Title = string.Empty, Key = " " });
                if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                    foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "COMMON_STATUS").ToList())
                        _statusList.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
                }
                StatusLst = _statusList;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }


        #endregion
    }
}