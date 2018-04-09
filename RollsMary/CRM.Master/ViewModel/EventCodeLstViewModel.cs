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
    class EventCodeLstViewModel : ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            if (__UcPagerVM != null) {
                __UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                __UcPagerVM.Cleanup();
            }
            __spvm.Cleanup();
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<EventCodeLstViewModel>(TypeKey);
            /**************************************************************/
        }

        #region constructor
        public EventCodeLstViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region private properties
        private char? __statusKey;
        private DataList<Option> __regionLst;
        private DateTime? __startDtKey;
        private ICommand __removeEventCode;
        private ICommand _editEventCode;
        private IMasterRepository __repository;
        private ObservableCollection<GetEventCodeResult> __eventCodeResultData;
        private ObservableCollection<Option> __statusLst;
        private SearchPanelViewModel __spvm;
        private string __cNameKey;
        private string __eventCodeKey;
        private string __regionKey;
        private UcPagerViewModel __UcPagerVM;
        #endregion private properties

        #region Public properties
        public UcPagerViewModel UcPagerVM {
            get {
                if (__UcPagerVM == null) {
                    __UcPagerVM = new UcPagerViewModel();
                    __UcPagerVM.PageNum = 1;
                    __UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return __UcPagerVM;
            }
        }
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
                RaisePropertyChanged("StatusLst");
            }
        }
        public ICommand editEventCode {
            get {
                if (_editEventCode == null) {
                    _editEventCode = new RelayCommand<object>((param) => EditEventCode(param));
                }
                return _editEventCode;
            }
        }
        public ICommand removeEventCode {
            get {
                if (__removeEventCode == null)
                    __removeEventCode = new RelayCommand<object>((param) => RemoveEventCode(param));
                return __removeEventCode;
            }
        }
        public ObservableCollection<GetEventCodeResult> EventCodeResultData {
            get { return __eventCodeResultData; }
            set { Set(() => EventCodeResultData, ref __eventCodeResultData, value); }
        }
        public DataList<Option> RegionLst {
            get { return __regionLst; }
            set {
                Set(() => RegionLst, ref __regionLst, value);
            }
        }
        #endregion

        #region public function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.EVENTCODELST;
            ModuleTitle = "EVENTCODELST";
            TitleName = Lang.typeEVENTCODELST_Core;
            base.Set_ViewModel();

        }
        public override void Preload() {
            //Set_CommandEnable(CommandLst.AddCommand, true);
            //Set_CommandEnable(CommandLst.SearchCommand, true);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.DelCommand, false);

            GetFilterResult(true);
            //LoadEventCodeData();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }
        #endregion

        #region private Function
        private void LoadStatus() {
            IsBusy = true;
            try {
                StatusLst = Helper.Utils.GetLookupList("COMMON_STATUS", false);
                StatusLst.Insert(0, new Option() { Title = string.Empty, Key = " " });
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private async void LoadEventCodeData() {
            IsBusy = true;
            try {
                GetEventCodeRt _rt = new GetEventCodeRt() {
                    pEventCode = __eventCodeKey,
                    pCName = __cNameKey,
                    pRegion = __regionKey,
                    pStartDt = __startDtKey,
                    pStatus = __statusKey,
                    bPageNum = __UcPagerVM.PageNum,
                    bPageSize = __UcPagerVM.PageSize,
                    pwLangcd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp

                };
                GetEventCodeRp _u = await __repository.GetEventCodeAsync(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetEventCodeResult[] _lst = _u.wLst;
                        string _sort = __UcPagerVM.SortParam ?? "";
                        if (!string.IsNullOrEmpty(_sort)) {
                            if (_sort.IndexOf("|wUpdDtFrom_DESC|") == 0) {//wRouteFrom
                                _lst = _lst.OrderByDescending(s => s.wUpdDt).ToArray();
                            }
                        }
                        EventCodeResultData = new ObservableCollection<GetEventCodeResult>(_lst);
                        __UcPagerVM.RecordCount = EventCodeResultData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (__spvm != null) {
                            __spvm.ShowShortSearchPanel();
                        }
                    } else {
                        __UcPagerVM.RecordCount = 0;
                        if (EventCodeResultData != null)
                            EventCodeResultData.Clear();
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

        private void LoadRegion() {
            try {
                DataList<Option> _regionLst = new DataList<Option>(Helper.Utils.GetLookupList("REGION"));
                RegionLst = _regionLst;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void GetFilterResult(bool pIsInit) {
            __cNameKey = null;
            __eventCodeKey = null;
            __regionKey = null;
            __startDtKey = null;
            __statusKey = null;
            if (!pIsInit) {
                __cNameKey = __spvm.wText2;
                __eventCodeKey = __spvm.wText1;
                __regionKey = __spvm.UcList1VM.Key;
                __statusKey = char.Parse(__spvm.UcList2VM.Key);

                if (__spvm.UcDateVM.wDate != null)
                    __startDtKey = __spvm.UcDateVM.wDate.Value.Date;
            }
        }
        #endregion

        #region Commands

        #region search
        public override void Run_SearchCommand() {
            GetFilterResult(false);
            SearchStr_Org = __spvm.GetSearchStr();
            __UcPagerVM.PageNum = 1;
            //LoadEventCodeData(); This command is run inside __UcPagerVM Property Changed.
            base.Run_SearchCommand();
        }
        #endregion

        #region Add
        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bData = EventCodeResultData, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.EVENTCODEDTL };
            CreatePopup(typeof(EventCodeDtlView), "", _param, true, ActionType.UPDATE);
            Run_Base_Command(CommandLst.SearchCommand);
        }
        #endregion

        #region Edit Event Code
        private void EditEventCode(object pRecord) {
            GetEventCodeResult _result = pRecord as GetEventCodeResult;
            ModelBase _param = new ModelBase() { bRowID = _result.RowID, bData = _result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.EVENTCODEDTL };
            CreatePopup(typeof(EventCodeDtlView), "", _param, true, ActionType.UPDATE);
            LoadEventCodeData();
        }
        #endregion

        #region Remove Command
        private void RemoveEventCode(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
            }
        }
        #endregion

        private async void OnDeleteData(GetEventCodeResult pRecord) {
            IsBusy = true;
            try {
                GetEventCodeResult result = pRecord;
                List<SetEventCodeResult> list = new List<SetEventCodeResult>();
                list.Add(
                    new SetEventCodeResult {
                        RowID = result.RowID,
                        wEventCode = result.wEventCode,
                        wCName = result.wCName,
                        wEName = result.wEName,
                        wRegion = result.wRegion,
                        wStartDt = result.wStartDt,
                        wEndDt = result.wEndDt,
                        wRemark = result.wRemark,
                        wYear = result.wYear,
                        wStatus = 'A',
                        wCrtBy = result.wCrtBy,
                        wCrtDt = result.wCrtDt,
                        wUpdDt = DateTime.Now,
                        wUpdBy = base.UpdateUserRid ?? 0
                    });
                SetEventCodeRt rt = new SetEventCodeRt();
                rt.bIp = LoginInfo.wCurrentIp;
                rt.pLst = list.ToArray();
                rt.bActionType = 'D';
                rt.bMainCompNo = LoginInfo.wCompMainNo;
                var _rp = __repository.SetEventCode(rt, ActionType.DELETE);
                if (_rp?.msg == "OK") {

                    LoadEventCodeData();

                    CRM.Share.Global.OptionLst.EventCodeLst.ClearEventCodeLst();
                } else {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wEventCode, ActionType.DELETE.ToString(), _rp?.msg));
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", Lang.wEventCode, ex.Message));
            } finally {
                IsBusy = false;
            }
        }

        #region ProcessAction
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteData(pParam.bData as GetEventCodeResult);
        }
        #endregion

        #region ResetCommand
        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.Reset();
            }

            GetFilterResult(true);
            LoadEventCodeData();
            base.Run_ResetCommand();
        }
        #endregion

        #endregion

        #region UC      
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__spvm == null) {
                    __spvm = new SearchPanelViewModel(this.FunctionCd);
                    __spvm.SearchPanelModel = new List<SearchPanelModel>();

                    LoadRegion();
                    LoadStatus();

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.Text1,
                            pSeq = 1,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pText_Text = Lang.wEventCode
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.Text2,
                            pSeq = 2,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pText_Text = Lang.wChineseEventName
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.UcList1,
                            pUcList_ItemListName = Lang.wRegion,
                            pVisibility = true,
                            pSeq = 3,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = RegionLst.ToList(),
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.Date,
                            pSeq = 4,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pDate_DateText = Lang.wStartDate,
                            pDateIsShowDate = true
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.UcList2,
                            pUcList_ItemListName = Lang.wStatus,
                            pVisibility = true,
                            pSeq = 5,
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
                        LoadEventCodeData();
                    }

                    break;
            }
        }

        #endregion
    }
}
