using CRM.Marketing.MarketingService;
using CRM.Marketing.Service;
using CRM.Marketing.View;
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
using System.Windows.Input;


namespace CRM.Marketing.ViewModel {
    public class CorpEventLstViewModel : ViewModelBase {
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
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CorpEventLstViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties
        private IMarketingRepository __repository;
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

        public CorpEventLstViewModel(IMarketingRepository pRepository) {
            __repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CORPEVENTLST;
            ModuleTitle = "CORPEVENTLST";
            TitleName = Lang.typeCORPEVENTLST_Core;
            base.Set_ViewModel();

        }
        public override void Preload() {

            //Set_CommandEnable(CommandLst.AddCommand, true);
            //Set_CommandEnable(CommandLst.SearchCommand, true);
            //Set_CommandEnable(CommandLst.ResetCommand, true);

            //LoadData();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        #region Command
        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.Reset();
            }
            __corpEventTypeKey = "";
            __statusKey = "";
            LoadData();
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            //SearchStr = __spvm.GetSearchStr();

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr = __spvm.GetSearchStr();
            SearchStr_Org = __spvm.GetSearchStr();
            __corpEventTypeKey = __spvm.UcList1VM.Key;
            __statusKey = __spvm.UcList2VM.Key;
            __UcPagerVM.PageNum = 1;

            base.Run_SearchCommand();
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bData = CorpEventLstData, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.CORPEVENTLST };
            CreatePopup(typeof(CorpEventDtlView), "", _param, true, ActionType.INSERT);
            Run_Base_Command(CommandLst.SearchCommand);
        }
        #endregion

        private bool __isReturnBusy = false;
        public bool IsReturnBusy {
            get { return __isReturnBusy; }
            set { Set(() => IsReturnBusy, ref __isReturnBusy, value); }
        }

        #region GridCommand

        #region EditBookingAirTicketCommand

        private ICommand __editGrid;
        public ICommand editGrid {
            get {
                if (__editGrid == null) {
                    __editGrid = new RelayCommand<object>((param) => EditData(param));
                }
                return __editGrid;
            }
        }

        private void EditData(object pRecord) {
            GetCorpEventLstResult _rec = pRecord as GetCorpEventLstResult;
            ModelBase _param = new ModelBase() { bData = _rec, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.CORPEVENTLST, bRowID = (pRecord as GetCorpEventLstResult).RowID };
            CreatePopup(typeof(CorpEventDtlView), "", _param, true, _param.bActionType);
            LoadData();
        }

        #endregion

        #endregion

        //Grid Command


        #region Data Binding
        private ObservableCollection<GetCorpEventLstResult> __CorpEventLstData;
        public ObservableCollection<GetCorpEventLstResult> CorpEventLstData {
            get { return __CorpEventLstData; }
            set { Set(() => CorpEventLstData, ref __CorpEventLstData, value); }
        }

        private ObservableCollection<Option> __CorpEventTypeLst;
        public ObservableCollection<Option> CorpEventTypeLst {
            get { return this.__CorpEventTypeLst; }
            set {
                Set(() => CorpEventTypeLst, ref __CorpEventTypeLst, value);
            }
        }
        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
            }
        }

        #endregion

        #region Function
        private string __corpEventTypeKey = "";
        private string __statusKey = "";

        private async void LoadData() {

            IsBusy = true;
            try {
                GetCorpEventLstRt _rt = new GetCorpEventLstRt() {
                    pEventName = __spvm.wText1,
                    pDateFrom = (__spvm.UcDateTimePeriod2VM != null) ? __spvm.UcDateTimePeriod2VM.wFmDate : null,
                    pDateTo = (__spvm.UcDateTimePeriod2VM != null) ? __spvm.UcDateTimePeriod2VM.wToDate : null,
                    pEventType = __corpEventTypeKey,
                    pStatus = string.IsNullOrEmpty(__statusKey) ? ' ' : Convert.ToChar(__statusKey),
                    pLangCd = LoginInfo.wUsrSysLang,
                    pPageSize = __UcPagerVM.PageSize,
                    pPageNum = __UcPagerVM.PageNum,
                    bIp = LoginInfo.wCurrentIp

                };
                GetCorpEventLstRp _u = await __repository.GetCorpEventLstAsync(_rt);

                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {

                        GetCorpEventLstResult[] _lst = _u.wLst;

                        CorpEventLstData = new ObservableCollection<GetCorpEventLstResult>(_lst);
                        __UcPagerVM.RecordCount = CorpEventLstData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (__spvm != null) {
                            __spvm.ShowShortSearchPanel();
                        }
                    } else {
                        __UcPagerVM.RecordCount = 0;
                        if (CorpEventLstData != null)
                            CorpEventLstData.Clear();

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

        private void LoadCorpEventType() {
            IsBusy = true;
            try {
                ObservableCollection<Option> _corpEventTypeLst = new ObservableCollection<Option>();
                _corpEventTypeLst.Add(new Option { Title = string.Empty, Key = "" });
                if (SysInfo.mLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                    foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "PROGRAMME_TYPE").ToList())
                        _corpEventTypeLst.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
                }
                CorpEventTypeLst = _corpEventTypeLst;

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }

        }
        private void LoadStatus() {
            IsBusy = true;
            try {
                ObservableCollection<Option> statusList = new ObservableCollection<Option>();
                statusList.Add(new Option { Title = string.Empty, Key = "" });
                if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                    foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "COMMON_STATUS").ToList())
                        statusList.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
                }
                StatusLst = statusList;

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

                    LoadCorpEventType();
                    LoadStatus();

                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.Text1,
                        pSeq = 1,
                        pText_Text = Lang.wName,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.DateTimePeriod2,
                        pSeq = 2,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pDatePeriod_txtDatePeriod = Lang.wDate,
                        pDatePeriod_IsShowDateShift = false,
                        pDatePeriod_IsShowTime = false
                    });

                    __spvm.SearchPanelModel.Add(
                      new SearchPanelModel {
                          pControl = SearchControl.UcList1,
                          pUcList_ItemListName = Lang.wCategoryName,
                          pVisibility = true,
                          pSeq = 3,
                          pParentPanel = ParentPanel.NormalPanel,
                          pUcList_ItemList = CorpEventTypeLst.ToList(),
                          pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                          pUcList_ShowType = UcListShowType.ComboBox
                      });
                    __spvm.SearchPanelModel.Add(
                     new SearchPanelModel {
                         pControl = SearchControl.UcList2,
                         pUcList_ItemListName = Lang.wStatus,
                         pVisibility = true,
                         pSeq = 4,
                         pParentPanel = ParentPanel.NormalPanel,
                         pUcList_ItemList = __statusLst.ToList(),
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
                        LoadData();
                    }

                    break;
            }
        }

        #endregion
    }
}
