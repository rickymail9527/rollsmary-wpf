using CRM.Master.MasterService;
using CRM.Master.Service;
using CRM.Master.View;
using CRM.Share.Global.OptionLst;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace CRM.Master.ViewModel {
    public class TicketCollectionPointLstViewModel : ViewModelBase {
        #region CLEANUP
        public override void Cleanup() {
            if (__ucPagerVM != null) {
                __ucPagerVM.PropertyChanged -= UcPagerVM_PropertyChanged;
                __ucPagerVM.Cleanup();
            }

            if (__searchPanelVM != null) {
                __searchPanelVM.Cleanup();
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<TicketCollectionPointLstViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region FIELDS
        private IMasterRepository __repository;

        private string __code = string.Empty;
        private string __name = string.Empty;
        private string __status = string.Empty;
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
                    __ucPagerVM = new UcPagerViewModel { PageSize = 100, PageNum = 1 };
                    __ucPagerVM.PropertyChanged += UcPagerVM_PropertyChanged;
                }

                return __ucPagerVM;
            }
        }

        private ObservableCollection<GetTicketCollectionPointLstResult> __ticketCollectionPointLst;
        public ObservableCollection<GetTicketCollectionPointLstResult> TicketCollectionPointLst {
            get { return __ticketCollectionPointLst; }
            set { Set(() => TicketCollectionPointLst, ref __ticketCollectionPointLst, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }
        #endregion

        #region ICOMMAND
        private ICommand __editCommand;
        public ICommand EditCommand {
            get { return __editCommand ?? (__editCommand = new RelayCommand<GetTicketCollectionPointLstResult>(Edit)); }
        }

        private ICommand __removeCommand;
        public ICommand RemoveCommand {
            get { return __removeCommand ?? (__removeCommand = new RelayCommand<GetTicketCollectionPointLstResult>(Remove)); }
        }
        #endregion

        #region CONSTRUCTOR
        public TicketCollectionPointLstViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.CRMTICKETCOLLECTIONPOINTLST;
            ModuleTitle = "CRMTICKETCOLLECTIONPOINTLST";
            TitleName = Lang.typeCRMTICKETCOLLECTIONPOINTLST_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.DelCommand, false);

            this.SearchStr = null;

            this.OnLoaded();
        }

        private async void OnLoaded() {
            this.IsBusy = true;

            await this.LoadSearchPanelData();
            this.SearchPanelVM.ShowShortSearchPanel();

            this.IsBusy = false;

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_AddCommand() {
            var _param = new ModelBase() {
                bData = TicketCollectionPointLst,
                bActionType = ActionType.INSERT,
                bFunctionCd = ViewModelCode.CRMTICKETCOLLECTIONPOINTDTL
            };
            CreatePopup(typeof(TicketCollectionPointDtlView), string.Empty, _param, true, ActionType.UPDATE);

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_ResetCommand() {
            SearchPanelVM.Reset();

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_SearchCommand() {
            __code = SearchPanelVM.wText1;
            __name = SearchPanelVM.wText2;
            __status = SearchPanelVM.UcList1VM.Key;

            SearchStr = SearchPanelVM.GetSearchStr();

            UcPagerVM.PageNum = 1;
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteTicketCollectionPoint(pParam.bData as GetTicketCollectionPointLstResult);
        }
        #endregion

        #region PROPERTY CHANGED EVENT
        private async void UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    // 翻頁時，如果搜索條件有改變，必須要輸入行動碼才能Load數據
                    if (SearchStr != SearchPanelVM.GetSearchStr()) {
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
            try {
                ObservableCollection<Option> _statusLst = null;

                await Task.Run(() => {
                    Parallel.Invoke(
                        () => Thread.Sleep(500), // 此處要加個延時，否則線程切換會導致界面卡比較長時間
                        () => _statusLst = LookupLst.Get("COMMON_STATUS"));
                });

                this.StatusLst = _statusLst;

                this.SearchPanelVM = this.GetSearchPanelVM();
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private async Task LoadData() {
            try {
                var _rp = await Task.Run(() => this.LoadData(UcPagerVM.PageSize, UcPagerVM.PageNum));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0) {
                    TicketCollectionPointLst = new ObservableCollection<GetTicketCollectionPointLstResult>(list);
                    UcPagerVM.RecordCount = list.First()?.wRecordCount ?? 0;

                    SearchPanelVM.ShowShortSearchPanel();
                } else {
                    TicketCollectionPointLst?.Clear();
                    UcPagerVM.RecordCount = 0;
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private GetTicketCollectionPointLstRp LoadData(int pPageSize, int pPageNum) {
            var _rt = new GetTicketCollectionPointLstRt() {
                pCode = __code.IsNull(string.Empty),
                pName = __name.IsNull(string.Empty),
                pStatus = __status.IsNull(" ")[0],
                bPageNum = pPageNum,
                bPageSize = pPageSize,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return __repository.GetTicketCollectionPointLst(_rt);
        }

        private GetTicketCollectionPointLstResult[] LoadDataCallback(GetTicketCollectionPointLstRp _rp) {
            var _lst = default(GetTicketCollectionPointLstResult[]);

            if (_rp?.msg == "OK") {
                if (_rp.wLst?.Length > 0) {
                    _lst = _rp.wLst;

                    string _sort = UcPagerVM.SortParam ?? string.Empty;
                    if (!string.IsNullOrEmpty(_sort)) {
                        if (_sort.IndexOf("|wCode_DESC|") == 0) {//wCode
                            _lst = _lst.OrderByDescending(s => s.wCode).ToArray();
                        } else if (_sort.IndexOf("|wCode|") == 0) {
                            _lst = _lst.OrderBy(s => s.wCode).ToArray();
                        } else if (_sort.IndexOf("|wName_DESC|") == 0) {//wName
                            _lst = _lst.OrderByDescending(s => s.wName).ToArray();
                        } else if (_sort.IndexOf("|wName|") == 0) {
                            _lst = _lst.OrderBy(s => s.wName).ToArray();
                        } else if (_sort.IndexOf("|wIsHotel_DESC|") == 0) { //wIsHotel
                            _lst = _lst.OrderByDescending(s => s.wHasFerryTic).ToArray();
                        } else if (_sort.IndexOf("|wIsHotel|") == 0) {
                            _lst = _lst.OrderBy(s => s.wHasFerryTic).ToArray();
                        } else if (_sort.IndexOf("|wIsAirTic_DESC|") == 0) {//wIsAirTic
                            _lst = _lst.OrderByDescending(s => s.wHasAirTic).ToArray();
                        } else if (_sort.IndexOf("|wIsAirTic|") == 0) {
                            _lst = _lst.OrderBy(s => s.wHasAirTic).ToArray();
                        } else if (_sort.IndexOf("|wIsShowTic_DESC|") == 0) { //wIsShowTic
                            _lst = _lst.OrderByDescending(s => s.wHasCheckInService).ToArray();
                        } else if (_sort.IndexOf("|wIsShowTic|") == 0) {
                            _lst = _lst.OrderBy(s => s.wHasCheckInService).ToArray();
                        } else if (_sort.IndexOf("|wIsShowTic_DESC|") == 0) { //wStatus
                            _lst = _lst.OrderByDescending(s => s.wHasShowTic).ToArray();
                        } else if (_sort.IndexOf("|wIsShowTic|") == 0) {
                            _lst = _lst.OrderBy(s => s.wHasShowTic).ToArray();
                        } else if (_sort.IndexOf("|wStatus_DESC|") == 0) { //wStatus
                            _lst = _lst.OrderByDescending(s => s.wStatus).ToArray();
                        } else if (_sort.IndexOf("|wStatus|") == 0) {
                            _lst = _lst.OrderBy(s => s.wStatus).ToArray();
                        } else if (_sort.IndexOf("|wSeqNo_DESC|") == 0) { //wSeqNo
                            _lst = _lst.OrderByDescending(s => s.wSeqNo).ToArray();
                        } else if (_sort.IndexOf("|wSeqNo|") == 0) {
                            _lst = _lst.OrderBy(s => s.wSeqNo).ToArray();
                        } else if (_sort.IndexOf("|wUpdByCName_DESC|") == 0) { //wUpdBy
                            _lst = _lst.OrderByDescending(s => s.wUpdByCName).ToArray();
                        } else if (_sort.IndexOf("|wUpdByCName|") == 0) {
                            _lst = _lst.OrderBy(s => s.wUpdByCName).ToArray();
                        }
                    }
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                if (_rp != null)
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }

            return _lst;
        }
        #endregion

        #region PRIVATE FUNCTION
        private async void Edit(GetTicketCollectionPointLstResult result) {
            var _param = new ModelBase() {
                bRowID = result.RowID,
                bData = result,
                bActionType = ActionType.UPDATE,
                bFunctionCd = ViewModelCode.CRMTICKETCOLLECTIONPOINTDTL
            };
            CreatePopup(typeof(TicketCollectionPointDtlView), string.Empty, _param, true, ActionType.UPDATE);

            this.IsBusy = true;
            await this.LoadData();
            this.IsBusy = false;
        }

        private void Remove(GetTicketCollectionPointLstResult result) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = result });
            }
        }

        private async void OnDeleteTicketCollectionPoint(GetTicketCollectionPointLstResult result) {
            try {
                // Check經手人，如果沒有，提示經手人錯誤
                long pUpdBy = base.UpdateUserRid.GetValueOrDefault(0);
                if (pUpdBy <= 0)
                    throw new ArgumentException(Lang.global_msgMissActionCode);

                this.IsBusy = true;

                var _rt = new SetTicketCollectionPointRt {
                    bActionType = 'D',
                    bNonceToken = Guid.NewGuid().ToString(),
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bIp = LoginInfo.wCurrentIp
                };
                _rt.pLst = new[] {
                    new SetTicketCollectionPointResult {
                        RowID = result.RowID,
                        wIsAirTic = result.wHasAirTic,
                        wIsCheckInService = result.wHasCheckInService,
                        wIsFerryTic = result.wHasFerryTic,
                        wIsShowTic = result.wHasShowTic,
                        wIsVisa = result.wHasVisa,
                        wStatus = 'T',
                        wUpdDt = DateTime.Now,
                        wUpdBy = pUpdBy,
                    }
                };

                var _rp = await Task.Run(() => __repository.SetTicketCollectionPoint(_rt, ActionType.DELETE));
                if (_rp.msg != "OK") {
                    ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Ticket Collection Point", _rp.msg));
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgDelSuccess);

                    await this.LoadData();

                    CRM.Share.Global.OptionLst.TicketCollectionPointLst.Cleanup();//取票地点有更新，则清空重新Load 取票地点
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Ticket Collection Point", e.Message));
            } finally {
                IsBusy = false;
            }

        }

        private SearchPanelViewModel GetSearchPanelVM() {
            var _spvm = new SearchPanelViewModel(this.FunctionCd) {
                ItemList = new DataList<Option>(),
                SelectedItem = new Option(),
                SearchPanelModel = new List<SearchPanelModel>(),
                ItemListConfig = true
            };

            _spvm.SearchPanelModel.Add(
              new SearchPanelModel {
                  pControl = SearchControl.Text1,
                  pSeq = 2,
                  pVisibility = true,
                  pParentPanel = ParentPanel.NormalPanel,
                  pText_Text = Lang.wCode

              });

            _spvm.SearchPanelModel.Add(
               new SearchPanelModel {
                   pControl = SearchControl.Text2,
                   pSeq = 3,
                   pVisibility = true,
                   pParentPanel = ParentPanel.NormalPanel,
                   pText_Text = Lang.wName

               });

            _spvm.SearchPanelModel.Add(
              new SearchPanelModel {
                  pControl = SearchControl.UcList1,
                  pSeq = 4,
                  pVisibility = true,
                  pParentPanel = ParentPanel.NormalPanel,
                  pUcList_ItemListName = Lang.wStatus,
                  pUcList_ItemList = StatusLst.ToList(),
                  pUcList_SelectionMode = SelectionMode.Single,
                  pUcList_ShowType = UcListShowType.ComboBox

              });

            return _spvm;
        }
        #endregion
    }
}