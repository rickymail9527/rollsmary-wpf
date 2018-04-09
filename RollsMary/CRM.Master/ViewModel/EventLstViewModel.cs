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
using System.Threading;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Input;

namespace CRM.Master.ViewModel {
    class EventLstViewModel : ViewModelBase {
        #region CLEANUP
        public override void Cleanup() {
            if (UcPagerVM != null) {
                UcPagerVM.PropertyChanged -= UcPagerVM_PropertyChanged;
                UcPagerVM.Cleanup();
            }
            __searchPanelVM.Cleanup();
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<EventLstViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region FIELDS
        private IMasterRepository __repository;

        private char? __statusKey;
        private string __name = string.Empty;
        private string __code = string.Empty;
        private DateTime? __startDate = DateTime.MinValue;
        private DateTime? __endDate = DateTime.MaxValue;
        #endregion

        #region PROPERTY
        private SearchPanelViewModel __searchPanelVM;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__searchPanelVM == null) {
                    __searchPanelVM = new SearchPanelViewModel(this.FunctionCd) {
                        SearchPanelModel = new List<SearchPanelModel>()
                    };
                    __searchPanelVM.ShowShortSearchPanel();
                }

                return __searchPanelVM;
            }
            private set { Set(() => SearchPanelVM, ref __searchPanelVM, value); }
        }

        private UcPagerViewModel __ucPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__ucPagerVM == null) {
                    __ucPagerVM = new UcPagerViewModel() { PageSize = 20, PageNum = 1 };
                    __ucPagerVM.PropertyChanged += UcPagerVM_PropertyChanged;
                }

                return __ucPagerVM;
            }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        private ObservableCollection<GetEventLstResult> __eventLst;
        public ObservableCollection<GetEventLstResult> EventLst {
            get { return __eventLst; }
            set { Set(() => EventLst, ref __eventLst, value); }
        }
        #endregion

        #region ICOMMAND
        private ICommand __editCommand;
        public ICommand EditCommand {
            get { return __editCommand ?? (__editCommand = new RelayCommand<object>(Edit)); }
        }

        private ICommand __removeCommand;
        public ICommand RemoveCommand {
            get { return __removeCommand ?? (__removeCommand = new RelayCommand<object>(Remove)); }
        }
        #endregion

        #region CONSTRUCTOR
        public EventLstViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CRMEVENTLST;
            ModuleTitle = "CRMEVENTLST";
            TitleName = Lang.typeCRMEVENTLST_Core;

            base.Set_ViewModel();

        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.DelCommand, false);

            this.OnLoaded();
        }

        private async void OnLoaded() {
            this.IsBusy = true;

            await this.LoadSearchPanelData();
            this.SearchPanelVM.ShowShortSearchPanel();

            this.IsBusy = false;

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override async void Run_ResetCommand() {
            SearchPanelVM.Reset();

            GetFilterResult(true);

            this.IsBusy = true;
            await this.LoadData();
            this.IsBusy = false;
        }

        public override void Run_SearchCommand() {
            GetFilterResult(false);
            SearchStr_Org = SearchPanelVM.GetSearchStr();
            UcPagerVM.PageNum = 1;
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.CRMEVENTDTL };
            CreatePopup(typeof(EventDtlView), "", _param, true, ActionType.INSERT);

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteEvent(pParam.bData as GetEventLstResult);
        }
        #endregion

        #region PROPERTY CHANGED EVENT
        private async void UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    if (SearchStr_Org != SearchPanelVM.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        this.IsBusy = true;
                        await this.LoadData();
                        this.IsBusy = false;
                    }

                    break;
            }
        }
        #endregion

        #region Load Data
        private async Task LoadSearchPanelData() {
            ObservableCollection<Option> _statusLst = null;

            await Task.Factory.StartNew(() => {
                Parallel.Invoke(
                    () => Thread.Sleep(500),
                    () => _statusLst = this.LoadStatus());
            });

            this.StatusLst = _statusLst;

            this.SearchPanelVM = this.GetSearchPanelVM();
        }

        private ObservableCollection<Option> LoadStatus() {
            var _statusLst = new ObservableCollection<Option>() { new Option() { Title = string.Empty, Key = " " } };
            _statusLst.AddRange(Helper.Utils.GetLookupList("COMMON_STATUS", false));

            return _statusLst;
        }

        private async Task LoadData() {
            try {
                var _rp = await Task.Factory.StartNew(() => this.LoadData(UcPagerVM.PageSize, UcPagerVM.PageNum));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0) {
                    EventLst = new ObservableCollection<GetEventLstResult>(list);
                    UcPagerVM.RecordCount = list.FirstOrDefault()?.wRecordCount ?? 0;

                    SearchPanelVM.ShowShortSearchPanel();
                } else {
                    EventLst?.Clear();
                    UcPagerVM.RecordCount = 0;
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private GetEventLstRp LoadData(int pPageSize, int pPageNum) {
            var _rt = new GetEventLstRt() {
                pName = __name,
                pCode = __code,
                pStartDate = __startDate,
                pEndDate = __endDate,
                pStatus = __statusKey.ToString(),
                bPageNum = pPageNum,
                bPageSize = pPageSize,
                bIp = LoginInfo.wCurrentIp
            };

            return __repository.GetEventLst(_rt);
        }

        private GetEventLstResult[] LoadDataCallback(GetEventLstRp _rp) {
            GetEventLstResult[] list = null;

            if (_rp != null) {
                if (_rp.msg == "OK") {
                    if (_rp.wLst?.Length > 0) {
                        list = _rp.wLst;

                        string _sort = UcPagerVM.SortParam ?? "";
                        if (!string.IsNullOrEmpty(_sort)) {
                            if (_sort.IndexOf("|wUpdDtFrom_DESC|") == 0) {
                                list = list.OrderByDescending(s => s.wUpdDt).ToArray();
                            }
                        }
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            }

            return list;
        }
        #endregion

        #region PRIVATE FUNCTION
        private async void Edit(object pRecord) {
            var _result = pRecord as GetEventLstResult;
            ModelBase _param = new ModelBase() { bRowID = _result.RowID, bData = _result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.CRMEVENTDTL };
            CreatePopup(typeof(EventDtlView), "", _param, true, ActionType.UPDATE);

            this.IsBusy = true;
            await this.LoadData();
            this.IsBusy = false;
        }

        private void Remove(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
            }
        }

        private async void OnDeleteEvent(GetEventLstResult result) {
            try {
                this.IsBusy = true;

                var list = new[] {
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
                    }
                };

                var rt = new SetEventRt();
                rt.pLst = list;
                rt.bActionType = 'D';
                rt.bMainCompNo = LoginInfo.wCompMainNo;
                rt.bIp = LoginInfo.wCurrentIp;

                var _rp = await Task.Factory.StartNew(() => __repository.SetEvent(rt, ActionType.DELETE));
                if (_rp.msg != "OK") {
                    ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Delete Event", _rp.msg));
                } else {
                    await this.LoadData();
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", Lang.wEventCode, e.Message));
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
                __statusKey = char.Parse(__searchPanelVM.UcList1VM.Key);
                __name = __searchPanelVM.wText1;
                __code = __searchPanelVM.wText2;
                if (__searchPanelVM.UcDateVM.wDate != null)
                    __startDate = __searchPanelVM.UcDateVM.wDate.Value.Date;
                if (__searchPanelVM.UcDate2VM.wDate != null)
                    __endDate = __searchPanelVM.UcDate2VM.wDate.Value.Date;

            }
        }

        private SearchPanelViewModel GetSearchPanelVM() {
            var _spvm = new SearchPanelViewModel(this.FunctionCd) {
                SearchPanelModel = new List<SearchPanelModel>()
            };

            _spvm.SearchPanelModel.Add(
               new SearchPanelModel {
                   pName = "pName",
                   pControl = SearchControl.Text1,
                   pSeq = 1,
                   pVisibility = true,
                   pParentPanel = ParentPanel.NormalPanel,
                   pText_Text = Lang.txtCRMEventName
               });

            _spvm.SearchPanelModel.Add(
              new SearchPanelModel {
                  pName = "pCode",
                  pControl = SearchControl.Text2,
                  pSeq = 2,
                  pVisibility = true,
                  pParentPanel = ParentPanel.NormalPanel,
                  pText_Text = Lang.wCode
              });

            _spvm.SearchPanelModel.Add(
               new SearchPanelModel {
                   pName = "pStartDate",
                   pControl = SearchControl.Date,
                   pSeq = 3,
                   pVisibility = true,
                   pParentPanel = ParentPanel.NormalPanel,
                   pDate_DateText = Lang.txtStartdate,
                   pDateIsShowDate = true
               });

            _spvm.SearchPanelModel.Add(
              new SearchPanelModel {
                  pName = "pEndDate",
                  pControl = SearchControl.Date2,
                  pSeq = 4,
                  pVisibility = true,
                  pParentPanel = ParentPanel.NormalPanel,
                  pDate_DateText = Lang.txtEnddate,
                  pDateIsShowDate = true
              });

            _spvm.SearchPanelModel.Add(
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

            return _spvm;
        }
        #endregion
    }
}
