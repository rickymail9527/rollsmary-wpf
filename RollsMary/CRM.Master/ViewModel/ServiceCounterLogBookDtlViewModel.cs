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
using System.Windows;
using System.Windows.Input;

namespace CRM.Master.ViewModel {
    class ServiceCounterLogBookDtlViewModel : ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            __spvm.Cleanup();
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ServiceCounterLogBookDtlViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties
        private IMasterRepository __repository;
        private SearchPanelViewModel __spvm;
        private UcPagerViewModel _UcPagerVM;
        #endregion private properties


        public ServiceCounterLogBookDtlViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }
        private ObservableCollection<GetCounterLogLstResult> _ServiceCounterDtData;
        public ObservableCollection<GetCounterLogLstResult> ServiceCounterDtData {
            get { return _ServiceCounterDtData; }
            set { Set(() => ServiceCounterDtData, ref _ServiceCounterDtData, value); }
        }


        private bool __isClientSettingInfo;
        public bool IsClientSettingInfo {
            get { return __isClientSettingInfo; }
            set {
                Set(() => IsClientSettingInfo, ref __isClientSettingInfo, value);
                RaisePropertyChanged("IsClientSettingInfo");
            }
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.DIARYLST_COUNTER;
            ModuleTitle = "DIARYLST_COUNTER";
            TitleName = Lang.wCounterDiary; ;
            IsClientSettingInfo = true;
            base.Set_ViewModel();
        }

        private string _serviceCounter;
        public string ServiceCounter {
            get { return _serviceCounter; }
            set { Set(() => ServiceCounter, ref _serviceCounter, value); }
        }
        private string _serviceCounterNo;
        public string ServiceCounterNo {
            get { return _serviceCounterNo; }
            set { Set(() => ServiceCounterNo, ref _serviceCounterNo, value); }
        }

        private string _serviceDate;
        public string ServiceDate {
            get { return _serviceDate; }
            set { Set(() => ServiceDate, ref _serviceDate, value); }
        }
        private string _wStatusName;
        public string WStatusName {
            get { return _wStatusName; }
            set { Set(() => WStatusName, ref _wStatusName, value); }
        }
        private string _isShow;
        public string IsShow {
            get { return _isShow; }
            set { Set(() => IsShow, ref _isShow, value); }
        }

        private string _isShowAdd;
        public string IsShowAdd {
            get { return _isShowAdd; }
            set { Set(() => IsShowAdd, ref _isShowAdd, value); }
        }

        #region Command
        #region ResetCommand
        public override void Run_ResetCommand() {
            DateTime dt = string.IsNullOrEmpty(this.SearchPanelVM.UcDateVM.wDate.ToString()) ? DateTime.Now : Convert.ToDateTime(this.SearchPanelVM.UcDateVM.wDate.ToString());
            LoadServiceCounterLogData(dt, ServiceCounterNo);
            base.Run_ResetCommand();
        }
        #endregion
        #region AddCoomand
        private ICommand _addServiceCounterLog;
        public ICommand AddserviceCounterLog {
            get {
                if (_addServiceCounterLog == null) {
                    _addServiceCounterLog = new RelayCommand<object>((param) => AddServiceCounterLog(param));
                }
                return _addServiceCounterLog;
            }
        }

        private void AddServiceCounterLog(object pRecord) {
            GetCounterLogSheetResult result = new GetCounterLogSheetResult();
            ModelBase _param = new ModelBase() { bData = result, bRefNo = ServiceCounter, bGuid = ServiceCounterNo.ToString(), bFlowCd = WStatusName, bActionType = ActionType.INSERT };
            _param.bPageActionType = "ClientSettingPageGridList";
            bool isNew = CreatePopup(typeof(ServiceCounterRelativeToLogDtlView), "", _param, true, ActionType.INSERT);
            if (isNew)
                IsDirty = true;
            DateTime dt = string.IsNullOrEmpty(this.SearchPanelVM.UcDateVM.wDate.ToString()) ? DateTime.Now : Convert.ToDateTime(this.SearchPanelVM.UcDateVM.wDate.ToString());
            LoadServiceCounterLogData(dt, ServiceCounterNo);
            base.Run_AddCommand();
        }
        #endregion
        #region editCommand
        private ICommand _editServiceCounterLog;
        public ICommand editServiceCounterLog {
            get {
                if (_editServiceCounterLog == null) {
                    _editServiceCounterLog = new RelayCommand<object>((param) => EditServiceCounterLog(param));
                }
                return _editServiceCounterLog;
            }
        }

        private void EditServiceCounterLog(object pRecord) {
            if (!ValidationServiceCounterLog()) {
                return;
            }
            GetCounterLogLstResult result = pRecord as GetCounterLogLstResult;
            ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = result, bFlowCd = WStatusName, bActionType = ActionType.UPDATE };
            bool isNew = CreatePopup(typeof(ServiceCounterRelativeToLogDtlView), "", _param, true, ActionType.UPDATE);
            if (isNew)
                IsDirty = true;
            DateTime dt = string.IsNullOrEmpty(this.SearchPanelVM.UcDateVM.wDate.ToString()) ? DateTime.Now : Convert.ToDateTime(this.SearchPanelVM.UcDateVM.wDate.ToString());
            LoadServiceCounterLogData(dt, ServiceCounterNo);
        }
        #endregion
        #region removeCommand
        private ICommand _removeServiceCounterLog;
        public ICommand removeServiceCounterLog {
            get {
                if (_removeServiceCounterLog == null)
                    _removeServiceCounterLog = new RelayCommand<object>((param) => RemoveServiceCounterLog(param));
                return _removeServiceCounterLog;
            }
        }

        private void RemoveServiceCounterLog(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                IsBusy = true;
                try {
                    GetCounterLogLstResult _Result = pRecord as GetCounterLogLstResult;
                    __repository.SetCounterLog(new SetCounterLogRt() {
                        pLst = new[] { new SetCounterLogResult {
                            RowID=_Result.RowID,
                            wIsImportant=_Result.wIsImportantEvent
                    }},
                        bActionType = 'D',
                        bMainCompNo = LoginInfo.wCompMainNo
                    }, ActionType.DELETE);
                } catch (Exception ex) {
                    ShowMessage(DialogType.Error, string.Format("{0} - {1}", "ServiceCounter Delete", ex.Message));
                } finally {
                    IsBusy = false;
                }
                DateTime dt = string.IsNullOrEmpty(this.SearchPanelVM.UcDateVM.wDate.ToString()) ? DateTime.Now : Convert.ToDateTime(this.SearchPanelVM.UcDateVM.wDate.ToString());
                LoadServiceCounterLogData(dt, ServiceCounterNo);
            }
        }
        #region Validation add and modify 
        private bool ValidationServiceCounterLog() {
            return true;
        }
        #endregion
        #endregion
        #region Search Command
        public override bool Before_SearchCommand() {
            return base.Before_SearchCommand();
        }
        public override void Run_SearchCommand() {
            DateTime dt = string.IsNullOrEmpty(this.SearchPanelVM.UcDateVM.wDate.ToString()) ? DateTime.Now : Convert.ToDateTime(this.SearchPanelVM.UcDateVM.wDate.ToString());
            LoadServiceCounterLogData(dt, ServiceCounterNo);
            base.Run_SearchCommand();
        }
        #endregion
        #endregion
        public override void Preload() {
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.AddCommand, false);
            //Set_CommandEnable(CommandLst.SearchCommand, true);
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                GetCounterLogSheetResult _serviceCounterLogResult = ParamIn.bData as GetCounterLogSheetResult;
                ServiceCounter = _serviceCounterLogResult.wCompName;
                ServiceCounterNo = _serviceCounterLogResult.wCompNo;
                ServiceDate = ((DateTime)_serviceCounterLogResult.wDate).ToString("yyyy-MM-dd"); //DateTime.Now.ToString("yyyy-MM-dd");//(_personResult.wDate).ToString("yyyy-MM-dd");
                WStatusName = _serviceCounterLogResult.wStatus;
                LoadServiceCounterLogData((DateTime)_serviceCounterLogResult.wDate, _serviceCounterLogResult.wCompNo);
                this.SearchPanelVM.UcDateVM.wDate = Convert.ToDateTime(ServiceDate);
                __spvm.wText1 = ServiceCounter;
            }
            base.Preload();
        }

        #region PersonTravelDocInfo
        private async void LoadServiceCounterLogData(DateTime dtime, string wCompNo) {
            GetServiceCounterLogDtRt _rt = new GetServiceCounterLogDtRt() {
                wCompNo = wCompNo,
                pDate = dtime,
                bLangCd = LoginInfo.wUsrSysLang,
                bPageNum = _UcPagerVM.PageNum,
                bPageSize = _UcPagerVM.PageSize
            };
            GetServiceCounterLogDtRp _u = await __repository.GetServiceCounterLogDtAsync(_rt, LoginInfo.wUsrSysLang);
            if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                ServiceCounterDtData = new ObservableCollection<GetCounterLogLstResult>(_u.wLst);
                _UcPagerVM.RecordCount = _u.wRecordCount ?? 0;
                //不是当天的日志  设置为不可更改删除

                IsShow = ((DateTime)this.SearchPanelVM.UcDateVM.wDate).ToString("yyyy-MM-dd") == DateTime.Now.ToString("yyyy-MM-dd") ? "true" : "false";

            } else {
                ServiceCounterDtData = null;
                _UcPagerVM.RecordCount = 0;
            }

            if (!_u.msg.Equals("OK") && _u.wRecordCount == null) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Search ServiceCounterLog", _u.msg));
            }
            // __spvm.wText3 = _u.wRecordCount.ToString() ?? "0";//記錄數随着查出来的記錄數总数改变

            //不是当天的日志  设置为不可新增          
            IsShowAdd = ServiceDate == DateTime.Now.ToString("yyyy-MM-dd") ? "true" : "false";

        }
        #endregion




        #region UC  
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__spvm == null) {
                    __spvm = new SearchPanelViewModel(this.FunctionCd);
                    __spvm.SearchPanelModel = new List<SearchPanelModel>();

                    __spvm.SearchPanelModel.Add(
                   new SearchPanelModel {
                       pControl = SearchControl.Text1,
                       pSeq = 1,
                       pVisibility = true,
                       pParentPanel = ParentPanel.NormalPanel,
                       pText_Text = Lang.txtCRMPlace,
                       pIsEnable = false

                   });
                    //date
                    __spvm.SearchPanelModel.Add(
                    new SearchPanelModel {
                        pControl = SearchControl.Date,
                        pUcList_ItemListName = Lang.txtDateOption,
                        pDate_DateText = Lang.txtDateOption,
                        pVisibility = true,
                        pSeq = 2,
                        pParentPanel = ParentPanel.NormalPanel,
                        pDateIsShowDate = true
                    });
                    //__spvm.SearchPanelModel.Add(
                    //new SearchPanelModel {
                    //    pControl = SearchControl.Text1,
                    //    pSeq = 3,
                    //    pVisibility = true,
                    //    pParentPanel = ParentPanel.NormalPanel,
                    //    pText_Text = Lang.txtRecordCount,
                    //    pIsEnable = false,
                    //});
                }
                return __spvm;
            }
        }
        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    // __UcPagerVM.PageSize = 999;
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
                    DateTime dt = string.IsNullOrEmpty(this.SearchPanelVM.UcDateVM.wDate.ToString()) ? DateTime.Now : Convert.ToDateTime(this.SearchPanelVM.UcDateVM.wDate.ToString());
                    LoadServiceCounterLogData(dt, ServiceCounterNo);
                    break;
            }
        }
        #endregion


    }
}
