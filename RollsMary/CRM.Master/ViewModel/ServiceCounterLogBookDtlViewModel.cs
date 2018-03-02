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
            FunctionCd = ViewModelCode.SERVICE_COUNTER_LOGDTBOOK;//"SERVICE_COUNTER_LOGDTBOOK";
            ModuleTitle = "SERVICE_COUNTER_LOGDTBOOK";
            TitleName = Lang.typeSERVICE_COUNTER_LOGDTBOOK_Core;
            IsClientSettingInfo = true;
            base.Set_ViewModel();
        }

        private string __serviceCounter;
        public string ServiceCounter {
            get { return __serviceCounter; }
            set { Set(() => ServiceCounter, ref __serviceCounter, value); }
        }

        private string __serviceCounterNo;
        public string ServiceCounterNo {
            get { return __serviceCounterNo; }
            set { Set(() => ServiceCounterNo, ref __serviceCounterNo, value); }
        }

        private long? __serviceCounterRid;
        public long? ServiceCounterRid {
            get { return __serviceCounterRid; }
            set { Set(() => ServiceCounterRid, ref __serviceCounterRid, value); }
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

        private bool _isEnbleUse;
        public bool IsEnbleUse {
            get { return _isEnbleUse; }
            set { Set(() => IsEnbleUse, ref _isEnbleUse, value); }
        }

        private bool _isEnbleAllInfo;
        public bool IsEnbleAllInfo {
            get { return _isEnbleAllInfo; }
            set { Set(() => IsEnbleAllInfo, ref _isEnbleAllInfo, value); }
        }


        #region Command
        #region ResetCommand
        public override void Run_ResetCommand() {
            DateTime dt = string.IsNullOrEmpty(this.SearchPanelVM.UcDateVM.wDate.ToString()) ? DateTime.Now : Convert.ToDateTime(this.SearchPanelVM.UcDateVM.wDate.ToString());
            LoadServiceCounterLogData(dt, this.ServiceCounterRid);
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
            var log = ParamIn.bData as GetCounterLogSheetResult;
            var result = new GetCounterLogLstResult() {
                wCompName = log.wCompName,
                wCompNo = log.wCompNo,
                wCompRid = log.wCompRid,
                wCounterCode = log.wCounterCode,
                wCounterName = log.wCounterName,
                wCounterRid = log.wCounterRid,
                wEventDateTime = Convert.ToDateTime(ServiceDate)
            };
            ModelBase _param = new ModelBase() { bData = result, bFlowCd = WStatusName, bActionType = ActionType.INSERT };
            _param.bPageActionType = "ClientSettingPageGridList";
            bool isNew = CreatePopup(typeof(ServiceCounterRelativeToLogDtlView), "", _param, true, ActionType.INSERT);
            if (isNew)
                IsDirty = true;
            DateTime dt = string.IsNullOrEmpty(this.SearchPanelVM.UcDateVM.wDate.ToString()) ? DateTime.Now : Convert.ToDateTime(this.SearchPanelVM.UcDateVM.wDate.ToString());
            LoadServiceCounterLogData(dt, this.ServiceCounterRid);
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
            ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = result, bFlowCd = WStatusName, bGuid = ServiceDate, bActionType = ActionType.UPDATE };
            bool isNew = CreatePopup(typeof(ServiceCounterRelativeToLogDtlView), "", _param, true, ActionType.UPDATE);
            if (isNew)
                IsDirty = true;
            DateTime dt = string.IsNullOrEmpty(this.SearchPanelVM.UcDateVM.wDate.ToString()) ? DateTime.Now : Convert.ToDateTime(this.SearchPanelVM.UcDateVM.wDate.ToString());
            LoadServiceCounterLogData(dt, this.ServiceCounterRid);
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
                        bIp = LoginInfo.wCurrentIp,
                        pLst = new[] { new GetCounterLogResult {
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
                LoadServiceCounterLogData(dt, this.ServiceCounterRid);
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
            _UcPagerVM.PageNum = 1;
            LoadServiceCounterLogData(dt, this.ServiceCounterRid);
            base.Run_SearchCommand();
        }
        #endregion

        #region SwitchCommand
        private ICommand _switchCommand;
        public ICommand SwitchCommand {
            get {
                if (_switchCommand == null) {
                    _switchCommand = new RelayCommand<object>((param) => SetIsEnbleAllInfo());
                }
                return _switchCommand;
            }
        }

        public void SetIsEnbleAllInfo() {
            IsEnbleAllInfo = true;
        }
        #endregion

        #endregion
        public override void Preload() {
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.AddCommand, false);
            //Set_CommandEnable(CommandLst.SearchCommand, true);
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                GetCounterLogSheetResult _serviceCounterLogResult = ParamIn.bData as GetCounterLogSheetResult;
                ServiceCounter = _serviceCounterLogResult.wCounterName;
                ServiceCounterNo = _serviceCounterLogResult.wCounterCode;
                ServiceCounterRid = _serviceCounterLogResult.wCounterRid;
                ServiceDate = _serviceCounterLogResult.wDate.GetValueOrDefault(DateTime.Now).ToString("yyyy-MM-dd"); //DateTime.Now.ToString("yyyy-MM-dd");//(_personResult.wDate).ToString("yyyy-MM-dd");
                WStatusName = _serviceCounterLogResult.wStatus;
                LoadServiceCounterLogData((DateTime)_serviceCounterLogResult.wDate, _serviceCounterLogResult.wCounterRid);
                this.SearchPanelVM.UcDateVM.wDate = Convert.ToDateTime(ServiceDate);
                __spvm.wText1 = ServiceCounter;
            }
            LoadStatusName();
            LoadIsEnable();
            base.Preload();
        }

        #region PersonTravelDocInfo
        private async void LoadServiceCounterLogData(DateTime dtime, long? wCounterRid) {
            GetServiceCounterLogDtRt _rt = new GetServiceCounterLogDtRt() {
                wCounterRid = wCounterRid ?? 0,
                pDate = dtime,
                bLangCd = LoginInfo.wUsrSysLang,
                bPageNum = _UcPagerVM.PageNum,
                bPageSize = _UcPagerVM.PageSize,
                bIp = LoginInfo.wCurrentIp
            };
            GetServiceCounterLogDtRp _u = await __repository.GetServiceCounterLogDtAsync(_rt, LoginInfo.wUsrSysLang);
            if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                ServiceCounterDtData = new ObservableCollection<GetCounterLogLstResult>(_u.wLst);
                _UcPagerVM.RecordCount = _u.wRecordCount ?? 0;
            } else {
                ServiceCounterDtData = null;
                _UcPagerVM.RecordCount = 0;
            }

            if (!_u.msg.Equals("OK") && _u.wRecordCount == null) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Search ServiceCounterLog", _u.msg));
            }
            // __spvm.wText3 = _u.wRecordCount.ToString() ?? "0";//記錄數随着查出来的記錄數总数改变
        }
        #endregion

        #region Save Command
        public override bool Before_SaveCommand() {
            return base.Before_SaveCommand();
        }
        public override void Run_SaveCommand() {
            SaveServiceCounterLog();
            base.Run_SaveCommand();
        }
        #endregion

        #region save ServiceCounterLog
        private void SaveServiceCounterLog() {
            SetServiceCounterLogRt _result = new SetServiceCounterLogRt() { bIp = LoginInfo.wCurrentIp };
            _result.pLst = new[] { new SetServiceCounterLogResult {
                wCode = ServiceCounterNo,
                wConterRid=ServiceCounterRid??0,
                wUpdBy = base.UpdateUserRid ?? 0,
                wUpdDt = DateTime.Now,
                wStatus =WStatusName==null?' ': WStatusName[0],
                wCrtBy = LoginInfo.wUserRid ?? 0,
                wDateTime = Convert.ToDateTime(ServiceDate)
            } };
            SetServerCounterLogRp _ult = __repository.SetServerCounterLog(_result, ActionType.INSERT);
            if (!_ult.msg.Equals("OK")) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", _ult.msg));
                return;
            } else {
                LoadIsEnable();
                ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
            }
        }
        #endregion

        #region Load StatusName
        private ObservableCollection<Option> __statusNameLst;
        public ObservableCollection<Option> StatusNameLst {
            get { return __statusNameLst; }
            set {
                Set(() => StatusNameLst, ref __statusNameLst, value);
            }
        }
        public void LoadStatusName() {
            //StatusNameLst.Add();
            ObservableCollection<Option> statusNameLst = new ObservableCollection<Option>();
            statusNameLst.Add(new Option { Title = Lang.txtAvailable, Key = "A" });
            statusNameLst.Add(new Option { Title = Lang.txtCRMSuspend, Key = "T" });
            StatusNameLst = statusNameLst;
        }
        #endregion

        #region Load isEnable
        public void LoadIsEnable() {
            //当天或者比当天大的日期  服务场馆状态不可更改
            string str = DateTime.Now.ToString("yyyy-MM-dd");
            if (DateTime.Compare(Convert.ToDateTime(ServiceDate), Convert.ToDateTime(str)) >= 0) {
                IsEnbleUse = false;
                IsEnbleAllInfo = false;
                Set_CommandEnable(CommandLst.SaveCommand, false);
            } else {
                //如果save按钮不可用 则没有权限修改服务櫃台状态
                var p = LoginInfo.RoleFunctionList.FirstOrDefault(q => q.wFunctionCd == FunctionCd && q.wActionType == "UPDATE");
                if (p?.wChkStaffCard == 'Y') {
                    IsEnbleUse = true;
                    IsEnbleAllInfo = false;
                } else {
                    IsEnbleUse = false;
                    IsEnbleAllInfo = false;
                }

            }
            //根据状态  设置为不可编辑
            IsShow = "true";
            IsShowAdd = WStatusName == "A" ? "true" : "false";
        }
        #endregion


        #region UC  
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__spvm == null) {
                    __spvm = new SearchPanelViewModel(this.FunctionCd);
                    __spvm.SearchPanelModel = new List<SearchPanelModel>();

                    // __spvm.SearchPanelModel.Add(
                    //new SearchPanelModel {
                    //    pControl = SearchControl.Text1,
                    //    pSeq = 1,
                    //    pVisibility = true,
                    //    pParentPanel = ParentPanel.NormalPanel,
                    //    pText_Text = Lang.txtCRMPlace,
                    //    pIsEnable = false

                    //});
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
                    LoadServiceCounterLogData(dt, this.ServiceCounterRid);
                    break;
            }
        }
        #endregion


    }
}
