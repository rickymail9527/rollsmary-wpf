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
    public class ShowTicketLstViewModel : ViewModelBase {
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
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ShowTicketLstViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties
        private IMasterRepository __repository;
        private UcPagerViewModel __UcPagerVM;
        private ObservableCollection<Option> __statusLst;
        private ObservableCollection<GetShow_MasterResult> __lvData;
        private string __wHeaderTitle;
        private bool _isVisibleCnt;
        private bool _isHiddenCnt;
        private bool __isSelectedItem;
        #endregion private properties

        #region public Properties
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
                RaisePropertyChanged("StatusLst");
            }
        }
        public UcPagerViewModel UcPagerVM {
            get {
                if (__UcPagerVM == null) {
                    __UcPagerVM = new UcPagerViewModel();
                    //__UcPagerVM.PageSize = 999;
                    __UcPagerVM.PageNum = 1;
                    __UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return __UcPagerVM;
            }
        }
        public string wHeaderTitle {
            get {
                return __wHeaderTitle;
            }
            set {
                Set(() => wHeaderTitle, ref __wHeaderTitle, value);
            }
        }
        public bool IsVisibleCnt {
            get {
                return _isVisibleCnt;
            }
            set {
                Set(() => IsVisibleCnt, ref _isVisibleCnt, value);
                this.IsHiddenCnt = !value;
            }
        }
        public bool IsHiddenCnt {
            get {
                return _isHiddenCnt;
            }
            set {
                Set(() => IsHiddenCnt, ref _isHiddenCnt, value);
            }

        }
        public bool IsSelectedItem {
            get {
                return __isSelectedItem;
            }
            set {
                Set(() => IsSelectedItem, ref __isSelectedItem, value);
            }
        }
        public ObservableCollection<GetShow_MasterResult> lvData {
            get { return __lvData; }
            set { Set(() => lvData, ref __lvData, value); }
        }
        #endregion

        #region constructor
        public ShowTicketLstViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region Private Function
        private string __txt1 = "";
        private string __key1 = " ";
        private async void LoadTicketSettingData() {
            IsBusy = true;
            try {
                GetShowRt _rt = new GetShowRt() {
                    pwName = string.IsNullOrEmpty(__txt1) ? "" : __txt1,
                    pwStatus = string.IsNullOrEmpty(__key1) ? "" : __key1.Trim(),
                    bPageNum = __UcPagerVM.PageNum,
                    bPageSize = __UcPagerVM.PageSize,
                    pLangcd = LoginInfo.wUsrSysLang
                };
                GetShowRp _u = await __repository.GetShowAsync(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetShow_MasterResult[] _lst = _u.wLst;
                        string _sort = __UcPagerVM.SortParam ?? "";
                        if (!string.IsNullOrEmpty(_sort)) {
                            if (_sort.IndexOf("|wName|") == 0) {
                                _lst = _lst.OrderBy(s => s.wName).ToArray();
                            } else if (_sort.IndexOf("|wStatus|") == 0) {
                                _lst = _lst.OrderBy(s => s.wStatus).ToArray();
                            } else if (_sort.IndexOf("|wUpdDt|") == 0) {
                                _lst = _lst.OrderBy(s => s.wUpdDt).ToArray();
                            }
                        }
                        if (__spvm != null) {
                            __spvm.ShowShortSearchPanel();
                        }
                        lvData = new ObservableCollection<GetShow_MasterResult>(_lst);
                        __UcPagerVM.RecordCount = lvData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                    } else {
                        __UcPagerVM.RecordCount = 0;
                        if (lvData != null)
                            lvData.Clear();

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

        #endregion Function

        #region public Function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.SHOWTICKETLST;
            ModuleTitle = "SHOWTICKETLST";
            TitleName = Lang.typeSHOWTICKETLST_Core;
            base.Set_ViewModel();

        }
        public override void Preload() {

            //Set_CommandEnable(CommandLst.AddCommand, true);
            //Set_CommandEnable(CommandLst.SearchCommand, true);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.DelCommand, false);

            LoadTicketSettingData();

            base.Preload();
        }
        #endregion

        #region Command
        #region Search Command
        public override bool Before_SearchCommand() {
            return base.Before_SearchCommand();
        }
        #endregion

        #region Run Command
        public override void Run_SearchCommand() {
            SearchStr = __spvm.GetSearchStr();
            __txt1 = __spvm.wText1;
            __key1 = __spvm.UcList1VM.Key;


            __UcPagerVM.PageNum = 1;
            //LoadTicketSettingData(); This command is run inside __UcPagerVM Property Changed.
            base.Run_SearchCommand();
        }
        #endregion

        #region Add Command
        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bData = lvData, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.SHOWTICKETDTL };

            CreatePopup(typeof(ShowTicketDtlView), "", _param, true, ActionType.UPDATE);

            LoadTicketSettingData();

            base.Run_AddCommand();

        }
        #endregion

        #region Remove Command
        private ICommand __removeShow;
        public ICommand removeShow {
            get {
                if (__removeShow == null)
                    __removeShow = new RelayCommand<object>((param) => RemoveShow(param));
                return __removeShow;
            }
        }
        private void RemoveShow(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
            }
        }
        #endregion

        private void OnDeleteData(GetShow_MasterResult pRecord) {
            IsBusy = true;
            try {
                GetShow_MasterResult result = pRecord;
                List<SetShowDetailsResult> list = new List<SetShowDetailsResult>();
                list.Add(
                    new SetShowDetailsResult {
                        RowID = result.RowID,
                        wName = result.wName,
                        wVenue = result.wVenue,
                        wContent = String.IsNullOrEmpty(result.wContent) ? " " : result.wContent,
                        wStartDate = result.wStartDate,
                        wEndDate = result.wEndDate,
                        wIsExtraName = result.wIsExtraName,
                        wPerformanceArea = string.IsNullOrWhiteSpace(result.wPerformanceArea) ? string.Empty : result.wPerformanceArea,
                        wSupplier = result.wSupplier,
                        wIsFullDay = result.wIsFullDay,
                        wHaveTicket = result.wHaveTicket,
                        wPerformanceDt = result.wPerformanceDt,
                        wSeqNo = result.wSeqNo,
                        wShowCatCode = result.wShowCatCode,
                        wStatus = result.wStatus,
                        wCrtDt = DateTime.Now,
                        wCrtBy = base.UpdateUserRid ?? 0,
                        wUpdBy = base.UpdateUserRid ?? 0,
                        wUpdDt = DateTime.Now
                    });
                SetShowDetailsRt rt = new SetShowDetailsRt();
                rt.pLst = list.ToArray();
                rt.bActionType = 'D';
                rt.bMainCompNo = LoginInfo.wCompMainNo;
                __repository.SetShowDetails(rt, ActionType.DELETE);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Show Delete", ex.Message));
            } finally {
                IsBusy = false;
            }

            LoadTicketSettingData();
        }


        #region ProcessAction
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteData(pParam.bData as GetShow_MasterResult);
        }
        #endregion

        #region ResetCommand
        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.Reset();
            }
            __txt1 = "";
            __key1 = " ";
            LoadTicketSettingData();
            base.Run_ResetCommand();
        }
        #endregion

        #region EditTikcetSettingCommand

        private ICommand _editTicketSetting;
        public ICommand editTicketSetting {
            get {
                if (_editTicketSetting == null) {
                    _editTicketSetting = new RelayCommand<object>((param) => EditTicketSetting(param));
                }
                return _editTicketSetting;
            }
        }

        private void EditTicketSetting(object pRecord) {
            GetShow_MasterResult _result = pRecord as GetShow_MasterResult;
            ModelBase _param = new ModelBase() { bRowID = _result.RowID, bData = _result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.SHOWTICKETDTL };
            CreatePopup(typeof(ShowTicketDtlView), "", _param, true, ActionType.UPDATE);
            LoadTicketSettingData();
        }
        #endregion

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
                            pControl = SearchControl.Text1,
                            pSeq = 1,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pText_Text = Lang.wNameOfShow

                        });

                    __spvm.SearchPanelModel.Add(
                      new SearchPanelModel {
                          pControl = SearchControl.UcList1,
                          pVisibility = true,
                          pSeq = 2,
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
                    LoadTicketSettingData();
                    break;
            }
        }

        #endregion

    }
}