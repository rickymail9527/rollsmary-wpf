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
    class EventLstViewModel : ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            if (__UcPagerVM != null) {
                __UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                __UcPagerVM.Cleanup();
            }
            __spvm.Cleanup();
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<EventLstViewModel>(TypeKey);
            /**************************************************************/
        }

        #region constructor
        public EventLstViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region private properties
        private char? __statusKey;
        private ICommand __remove;
        private ICommand _edit;
        private IMasterRepository __repository;
        private ObservableCollection<GetEventLstResult> __eventLstResultData;
        private ObservableCollection<Option> __statusLst;
        private SearchPanelViewModel __spvm;
        private UcPagerViewModel __UcPagerVM;
        private DateTime? __startDate = DateTime.MinValue;
        private DateTime? __endDate = DateTime.MaxValue;
        private string __name = string.Empty;
        private string __code = string.Empty;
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
            set { Set(() => StatusLst, ref __statusLst, value); }
        }
        public ICommand edit {
            get {
                if (_edit == null) {
                    _edit = new RelayCommand<object>((param) => Edit(param));
                }
                return _edit;
            }
        }
        public ICommand remove {
            get {
                if (__remove == null)
                    __remove = new RelayCommand<object>((param) => Remove(param));
                return __remove;
            }
        }
        public ObservableCollection<GetEventLstResult> EventLstResultData {
            get { return __eventLstResultData; }
            set { Set(() => EventLstResultData, ref __eventLstResultData, value); }
        }
        #endregion

        #region public function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CRMEVENTLST;
            ModuleTitle = "CRMEVENTLST";
            TitleName = Lang.typeCRMEVENTLST_Core;
            base.Set_ViewModel();

        }
        public override void Preload() {
            Set_CommandEnable(CommandLst.DelCommand, false);

            //LoadTravelPackageTypeData();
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

        private async void LoadTravelPackageTypeData() {
            IsBusy = true;
            try {
                GetEventLstRt _rt = new GetEventLstRt() {
                    pName = __name,
                    pCode = __code,
                    pStartDate = __startDate,
                    pEndDate = __endDate,
                    pStatus = __statusKey.ToString(),
                    bPageNum = __UcPagerVM.PageNum,
                    bPageSize = __UcPagerVM.PageSize,
                    bIp = LoginInfo.wCurrentIp
                };
                GetEventLstRp _u = await __repository.GetEventLstAsync(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetEventLstResult[] _lst = _u.wLst;
                        string _sort = __UcPagerVM.SortParam ?? "";
                        if (!string.IsNullOrEmpty(_sort)) {
                            if (_sort.IndexOf("|wUpdDtFrom_DESC|") == 0) {
                                _lst = _lst.OrderByDescending(s => s.wUpdDt).ToArray();
                            }
                        }
                        EventLstResultData = new ObservableCollection<GetEventLstResult>(_lst);
                        __UcPagerVM.RecordCount = EventLstResultData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (__spvm != null) {
                            __spvm.ShowShortSearchPanel();
                        }
                    } else {
                        __UcPagerVM.RecordCount = 0;
                        if (EventLstResultData != null)
                            EventLstResultData.Clear();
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

        private void GetFilterResult(bool pIsInit) {
            __statusKey = null;
            __name = null;
            __code = null;
            __startDate = null;
            __endDate = null;
            if (!pIsInit) {
                __statusKey = char.Parse(__spvm.UcList1VM.Key);
                __name = __spvm.wText1;
                __code = __spvm.wText2;
                if (__spvm.UcDateVM.wDate != null)
                    __startDate = __spvm.UcDateVM.wDate.Value.Date;
                if (__spvm.UcDate2VM.wDate != null)
                    __endDate = __spvm.UcDate2VM.wDate.Value.Date;

            }
        }
        #endregion

        #region Commands

        #region search
        public override void Run_SearchCommand() {
            GetFilterResult(false);

            __UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }
        #endregion

        #region Add
        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bData = EventLstResultData, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.CRMEVENTDTL };
            CreatePopup(typeof(EventDtlView), "", _param, true, ActionType.INSERT);
            LoadTravelPackageTypeData();
            base.Run_AddCommand();
        }
        #endregion

        #region Edit 
        private void Edit(object pRecord) {
            GetEventLstResult _result = pRecord as GetEventLstResult;
            ModelBase _param = new ModelBase() { bRowID = _result.RowID, bData = _result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.CRMEVENTDTL };
            CreatePopup(typeof(EventDtlView), "", _param, true, ActionType.UPDATE);
            LoadTravelPackageTypeData();
        }
        #endregion

        #region Remove Command
        private void Remove(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
            }
        }
        #endregion

        private void OnDeleteData(GetEventLstResult pRecord) {
            IsBusy = true;
            try {
                GetEventLstResult result = pRecord;
                List<SetEventResult> list = new List<SetEventResult>();
                list.Add(
                    new SetEventResult {
                        wType = "MD",
                        RowID = result.RowID,
                        wCode = result.wCode,
                        wName = result.wName,
                        wStartDate = result.wStartDate,
                        wEndDate = result.wEndDate,
                        wColorRGB = result.wColorRGB.Length > 7 ? result.wColorRGB.Replace("#FF", "#") : result.wColorRGB,
                        wStatus = "A",
                        wCrtBy = result.wCrtBy,
                        wCrtDt = result.wCrtDt,
                        wUpdDt = DateTime.Now,
                        wUpdBy = base.UpdateUserRid ?? 0
                    });
                SetEventRt rt = new SetEventRt();
                rt.bIp = LoginInfo.wCurrentIp;
                rt.pLst = list.ToArray();
                rt.bActionType = 'D';
                rt.bMainCompNo = LoginInfo.wCompMainNo;
                __repository.SetEvent(rt, ActionType.DELETE);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", Lang.wEventCode, ex.Message));
            } finally {
                IsBusy = false;
            }

            LoadTravelPackageTypeData();
        }

        #region ProcessAction
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteData(pParam.bData as GetEventLstResult);
        }
        #endregion

        #region ResetCommand
        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.Reset();
            }

            GetFilterResult(true);
            LoadTravelPackageTypeData();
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

                    LoadStatus();

                    __spvm.SearchPanelModel.Add(
                       new SearchPanelModel {
                           pName = "pName",
                           pControl = SearchControl.Text1,
                           pSeq = 1,
                           pVisibility = true,
                           pParentPanel = ParentPanel.NormalPanel,
                           pText_Text = Lang.txtCRMEventName
                       });

                    __spvm.SearchPanelModel.Add(
                      new SearchPanelModel {
                          pName = "pCode",
                          pControl = SearchControl.Text2,
                          pSeq = 2,
                          pVisibility = true,
                          pParentPanel = ParentPanel.NormalPanel,
                          pText_Text = Lang.wCode
                      });

                    __spvm.SearchPanelModel.Add(
                       new SearchPanelModel {
                           pName = "pStartDate",
                           pControl = SearchControl.Date,
                           pSeq = 3,
                           pVisibility = true,
                           pParentPanel = ParentPanel.NormalPanel,
                           pDate_DateText = Lang.txtStartdate,
                           pDateIsShowDate = true
                       });

                    __spvm.SearchPanelModel.Add(
                      new SearchPanelModel {
                          pName = "pEndDate",
                          pControl = SearchControl.Date2,
                          pSeq = 4,
                          pVisibility = true,
                          pParentPanel = ParentPanel.NormalPanel,
                          pDate_DateText = Lang.txtEnddate,
                          pDateIsShowDate = true
                      });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.UcList1,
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
                    LoadTravelPackageTypeData();
                    break;
            }
        }

        #endregion
    }
}
