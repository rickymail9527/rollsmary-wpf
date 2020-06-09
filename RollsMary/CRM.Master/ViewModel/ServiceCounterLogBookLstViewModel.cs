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
using System.Threading.Tasks;
using System.Windows.Input;

namespace CRM.Master.ViewModel {
    class ServiceCounterLogBookLstViewModel : ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            __spvm.Cleanup();
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ServiceCounterLogBookLstViewModel>(TypeKey);
            /**************************************************************/
        }
        #region Constructor
        public ServiceCounterLogBookLstViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region private properties
        private IMasterRepository __repository;
        private SearchPanelViewModel __spvm;
        private UcPagerViewModel _UcPagerVM;
        private ObservableCollection<GetServiceCounterLogLstResult> __serviceCounterLogData;
        private ICommand __editServcieCounterLog;
        #endregion private properties

        #region Public Properties
        //public ObservableCollection<Option> StatusLst {
        //    get { return this.__statusLst; }
        //    set {
        //        Set(() => StatusLst, ref __statusLst, value);
        //        RaisePropertyChanged("StatusLst");
        //    }
        //}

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

        private bool __isClientSettingInfo;
        public bool IsClientSettingInfo {
            get { return __isClientSettingInfo; }
            set {
                Set(() => IsClientSettingInfo, ref __isClientSettingInfo, value);
                RaisePropertyChanged("IsClientSettingInfo");
            }
        }

        public ObservableCollection<GetServiceCounterLogLstResult> ServiceCounterLogData {
            get { return __serviceCounterLogData; }
            set { Set(() => ServiceCounterLogData, ref __serviceCounterLogData, value); }
        }
        #endregion



        #region Public function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.SERVICE_COUNTER_LOGBOOK;
            ModuleTitle = "SERVICE_COUNTER_LOGBOOK";
            TitleName = Lang.typeSERVICE_COUNTER_LOGBOOK_Core;
            IsClientSettingInfo = true;
            base.Set_ViewModel();
        }
        public override void Preload() {
            Set_CommandEnable(CommandLst.AddCommand, false);
            //Set_CommandEnable(CommandLst.SearchCommand, true);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Run_Base_Command(CommandLst.SearchCommand);
            //LoadServiceCountData();
            base.Preload();
        }
        #endregion

        #region Command
        #region Search Command
        public override bool Before_SearchCommand() {
            return base.Before_SearchCommand();
        }
        public override void Run_SearchCommand() {
            __txt1 = __spvm.wText1;
            SearchStr_Org = __spvm.GetSearchStr();
            _UcPagerVM.PageNum = 1;
            //LoadServiceCountData(); This command is run inside __UcPagerVM Property Changed.
            base.Run_SearchCommand();
        }
        #endregion
        #region ResetCommand
        public override void Run_ResetCommand() {
            __spvm?.Reset();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }
        #endregion
        #region EditServiceCounterLog
        public ICommand editServiceCounterLog {
            get {
                if (__editServcieCounterLog == null) {
                    __editServcieCounterLog = new RelayCommand<object>((param) => EditServiceCounterLog(param));
                }
                return __editServcieCounterLog;
            }
        }
        #endregion
        private void EditServiceCounterLog(object pRecord) {
            GetServiceCounterLogLstResult _result = pRecord as GetServiceCounterLogLstResult;
            ModelBase _param = new ModelBase() { bData = _result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.DIARYLST_COUNTER };
            CreatePopup(typeof(ServiceCounterLogBookDtlView), "", _param, true, ActionType.UPDATE);
            LoadServiceCountData();
        }
        #endregion Command

        #region private Function
        private string __txt1 = "";

        private async void LoadStatus() {
            IsBusy = true;
            try {

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private async void LoadServiceCountData() {
            IsBusy = true;
            try {

                GetServiceCounterLogLstRt _rt = new GetServiceCounterLogLstRt() {
                    pCounterName = string.IsNullOrEmpty(__txt1) ? "" : __txt1,
                    pDate = this.SearchPanelVM.UcDateVM.wDate.GetValueOrDefault(DateTime.Now.Date),
                    bLangCd = LoginInfo.wUsrSysLang,
                    bPageNum = _UcPagerVM.PageNum,
                    bPageSize = _UcPagerVM.PageSize,
                    bIp = LoginInfo.wCurrentIp
                };
                GetServiceCounterLogLstRp _u = await Task.Run(() => __repository.GetServiceCounterLogLst(_rt));
                if (_u.msg == "OK") {
                    if (_u.wLst?.Any() == true) {
                        ServiceCounterLogData = new ObservableCollection<GetServiceCounterLogLstResult>(_u.wLst);
                        _UcPagerVM.RecordCount = _u.wLst.First().wRecordCount ?? 0;
                        SetDICJ();
                        __spvm?.ShowShortSearchPanel();
                    } else {
                        ServiceCounterLogData?.Clear();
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

        private void SetDICJ() {
            if (LoginInfo.wIsDICJ) {
                ServiceCounterLogData = new ObservableCollection<GetServiceCounterLogLstResult>(from data in ServiceCounterLogData
                                                                                                join uc in SysInfo.UcCompany on data.wCompNo equals uc.wCompNo
                                                                                                select data);
                _UcPagerVM.RecordCount = ServiceCounterLogData.Count();
            }
        }

        #endregion
        #region UC  
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__spvm == null) {
                    __spvm = new SearchPanelViewModel(this.FunctionCd);
                    __spvm.SearchPanelModel = new List<SearchPanelModel>();
                    LoadStatus();
                    //date
                    __spvm.SearchPanelModel.Add(
                   new SearchPanelModel {
                       pControl = SearchControl.Date,
                       pUcList_ItemListName = Lang.txtDateOption,
                       pDate_DateText = Lang.txtDateOption,
                       pVisibility = true,
                       pSeq = 4,
                       pParentPanel = ParentPanel.NormalPanel,
                       pDateIsShowDate = true
                   });
                    __spvm.SearchPanelModel.Add(
                   new SearchPanelModel {
                       pControl = SearchControl.Text1,
                       pSeq = 2,
                       pVisibility = true,
                       pParentPanel = ParentPanel.NormalPanel,
                       pText_Text = Lang.txtCRMPlace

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
                        LoadServiceCountData();
                    }

                    break;
            }
        }

        #endregion

    }
}
