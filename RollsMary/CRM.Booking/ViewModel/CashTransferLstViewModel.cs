using CRM.Booking.BookingService;
using CRM.Booking.Service;
using CRM.Booking.View;
using CRM.Share.Global.OptionLst;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Base.Service;
using RollsMary.Base.View.Popup;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Helper.Report;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace CRM.Booking.ViewModel {
    public class CashTransferLstViewModel : ViewModelBase {

        #region CLEANUP
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucPagerVM != null) {
                __ucPagerVM.PropertyChanged -= UcPagerVM_PropertyChanged;
                __ucPagerVM.Cleanup();
            }
            __spvm.Cleanup();
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CashTransferLstViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion CLEANUP

        #region PRIVATE VARIABLES
        private string __statusKey;
        private IBookingRepository __repository;
        private string __outAgentCodeInKey;
        private string __refNoKey;
        private string __nonceGuid = Guid.NewGuid().ToString();
        private DateTime? __dateKey;
        private List<MultipleSelection<long>> __counterRidXMLKeys;
        #endregion PRIVATE VARIABLES

        #region PROPERTY
        private DataList<GetCashTransferLstResult> __cashTransferLstData;
        public DataList<GetCashTransferLstResult> CashTransferLstData {
            get { return __cashTransferLstData; }
            set { Set(() => CashTransferLstData, ref __cashTransferLstData, value); }
        }

        private DataList<Option> __statusLst;
        public DataList<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        private ObservableCollection<Option> __serviceCounterLst;
        public ObservableCollection<Option> ServiceCounterLst {
            get { return __serviceCounterLst; }
            set { Set(() => ServiceCounterLst, ref __serviceCounterLst, value); }
        }

        private ICommand __editCashTransferCommand;
        public ICommand EditCashTransferCommand {
            get {
                if (__editCashTransferCommand == null) {
                    __editCashTransferCommand = new RelayCommand<object>((param) => EditCashTransfer(param));
                }
                return __editCashTransferCommand;
            }
        }

        private ICommand __removeCashTransferCommand;
        public ICommand RemoveCashTransferCommand {
            get {
                if (__removeCashTransferCommand == null) {
                    __removeCashTransferCommand = new RelayCommand<object>((param) => RemoveCashTransfer(param));
                }
                return __removeCashTransferCommand;
            }
        }

        private SearchPanelViewModel __spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__spvm == null) {
                    __spvm = new SearchPanelViewModel(this.FunctionCd);
                    __spvm.SearchPanelModel = new List<SearchPanelModel>();

                    LoadStatus();
                    LoadServiceCounter();

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.Text1,
                            pSeq = 1,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pText_Text = Lang.txtCashTransferRefNo
                        }
                        );

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.AgentCode,
                            pSeq = 2,
                            pVisibility = true,
                            pAgentCode_Text = Lang.txtOutAgentCodeIn
                        });

                    __spvm.SearchPanelModel.Add(
                       new SearchPanelModel {
                           pControl = SearchControl.Date,
                           pSeq = 3,
                           pVisibility = true,
                           pParentPanel = ParentPanel.NormalPanel,
                           pDate_DateText = Lang.wDate,
                           pDateIsShowDate = true
                       });

                    __spvm.SearchPanelModel.Add(
                      new SearchPanelModel {
                          pName = "pDebitCounterRidXML",
                          pControl = SearchControl.UcList2,
                          pSeq = 4,
                          pVisibility = true,
                          pParentPanel = ParentPanel.NormalPanel,
                          pUcList_ItemList = ServiceCounterLst.ToList(),
                          pUcList_ItemListName = Lang.txtInCounterRidByName,
                          pUcList_SelectionMode = SelectionMode.Multiple,
                          pUcList_ShowType = UcListShowType.ListBox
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

                    __spvm.UcAgentCodeVM.IsPopup = false;
                    __spvm.UcAgentCodeVM.IsShowAgentRemark = false;
                }
                return __spvm;
            }
        }

        private UcPagerViewModel __ucPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__ucPagerVM == null) {
                    __ucPagerVM = new UcPagerViewModel();
                    __ucPagerVM.PageSize = 100;
                    __ucPagerVM.PageNum = 1;
                    __ucPagerVM.PropertyChanged += UcPagerVM_PropertyChanged;
                }
                return __ucPagerVM;
            }
        }
        #endregion PROPERTY

        #region CONSTRUCTOR
        public CashTransferLstViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion CONSTRUCTOR

        #region OVERRIDE FUNCTIONS
        public override void Preload() {
            Set_CommandEnable(CommandLst.DelCommand, false);

            GetFilterResult(true);
            Run_Base_Command(CommandLst.SearchCommand);
            //LoadData();
            base.Preload();
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteDataAsync(pParam.bData as GetCashTransferLstResult);
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
            CreatePopup(typeof(CashTransferDtlView), "", _param, true, ActionType.UPDATE);
            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_ResetCommand() {
            __spvm?.Reset();

            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override void Run_SearchCommand() {
            GetFilterResult(false);
            SearchStr_Org = __spvm.GetSearchStr();
            __ucPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.CASHTRANSFERLST;
            ModuleTitle = "CASHTRANSFERLST";
            TitleName = Lang.typeCASHTRANSFERLST_Core;
            base.Set_ViewModel();
        }
        #endregion OVERRIDE FUNCTIONS

        #region EVENTS
        private void UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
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

        public async override void Run_ListViewExportAllCommand(object pListView) {
            this.IsBusy = true;

            GetCashTransferLstRt _rt = new GetCashTransferLstRt() {
                pRefNo = __refNoKey,
                pInAgentCodeIn = __outAgentCodeInKey,
                pCashTransferStatus = __statusKey,
                bLangCd = LoginInfo.wUsrSysLang,
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bIp = LoginInfo.wCurrentIp
            };
            var _rp = await Task.Factory.StartNew(() => __repository.GetCashTransferLst(_rt));
            if (_rp != null && _rp.wLst?.Length > 0) {
                ExportToExcel.ExportFromListView<GetCashTransferLstResult>(pListView as ListView, _rp.wLst);
            }

            base.Run_ListViewExportAllCommand(pListView);

            this.IsBusy = false;
        }
        #endregion EVENTS

        #region ASYNC CALLS
        private async void LoadData() {
            IsBusy = true;
            try {
                GetCashTransferLstRt _rt = new GetCashTransferLstRt() {
                    pRefNo = __refNoKey,
                    pInAgentCodeIn = __outAgentCodeInKey,
                    pCashTransferStatus = __statusKey,
                    pTranDt = __dateKey,
                    pTranDate = __dateKey?.ToString(ConstantString.STR_DATETIME),
                    pCounterRidXML = __counterRidXMLKeys.ToArray(),
                    bLangCd = LoginInfo.wUsrSysLang,
                    bPageNum = UcPagerVM.PageNum,
                    bPageSize = UcPagerVM.PageSize,
                    bIp = LoginInfo.wCurrentIp
                };
                GetCashTransferLstRp _u = await Task.Factory.StartNew(() => __repository.GetCashTransferLst(_rt));
                CashTransferLstData = new DataList<GetCashTransferLstResult>();

                if (_u.msg == "OK") {
                    if (_u.wLst?.Length > 0) {
                        List<GetCashTransferLstResult> _lst = _u.wLst.ToList();

                        string _sort = __ucPagerVM.SortParam ?? "";
                        if (!string.IsNullOrEmpty(_sort)) {
                            if (_sort.IndexOf("|wRefNo_DESC|") == 0) {
                                _lst = _lst.OrderByDescending(s => s.wRefNo).ToList();
                            } else if (_sort.IndexOf("|wRefNo|") == 0) {
                                _lst = _lst.OrderBy(s => s.wRefNo).ToList();
                            } else if (_sort.IndexOf("|wInCounterRid_DESC|") == 0) {
                                _lst = _lst.OrderByDescending(s => s.wInCounterRid).ToList();
                            } else if (_sort.IndexOf("|wInCounterRid|") == 0) {
                                _lst = _lst.OrderBy(s => s.wInCounterRid).ToList();
                            } else if (_sort.IndexOf("|wOutAgentCodeIn_DESC|") == 0) {
                                _lst = _lst.OrderByDescending(s => s.wOutAgentCodeIn).ToList();
                            } else if (_sort.IndexOf("|wOutAgentCodeIn|") == 0) {
                                _lst = _lst.OrderBy(s => s.wOutAgentCodeIn).ToList();
                            } else if (_sort.IndexOf("|wInAgentCodeIn_DESC|") == 0) {
                                _lst = _lst.OrderByDescending(s => s.wInAgentCodeIn).ToList();
                            } else if (_sort.IndexOf("|wInAgentCodeIn|") == 0) {
                                _lst = _lst.OrderBy(s => s.wInAgentCodeIn).ToList();
                            } else if (_sort.IndexOf("|wIsAuthorized_DESC|") == 0) {
                                _lst = _lst.OrderByDescending(s => s.wIsAuthorized).ToList();
                            } else if (_sort.IndexOf("|wIsAuthorized|") == 0) {
                                _lst = _lst.OrderBy(s => s.wIsAuthorized).ToList();
                            } else if (_sort.IndexOf("|wCurrCd_DESC|") == 0) {
                                _lst = _lst.OrderByDescending(s => s.wInCurrCd).ToList();
                            } else if (_sort.IndexOf("|wCurrCd|") == 0) {
                                _lst = _lst.OrderBy(s => s.wInCurrCd).ToList();
                            } else if (_sort.IndexOf("|wAmount_DESC|") == 0) {
                                _lst = _lst.OrderByDescending(s => s.wInAmount).ToList();
                            } else if (_sort.IndexOf("|wAmount|") == 0) {
                                _lst = _lst.OrderBy(s => s.wInAmount).ToList();
                            } else if (_sort.IndexOf("|wRemark_DESC|") == 0) {
                                _lst = _lst.OrderByDescending(s => s.wRemark).ToList();
                            } else if (_sort.IndexOf("|wRemark|") == 0) {
                                _lst = _lst.OrderBy(s => s.wRemark).ToList();
                            } else if (_sort.IndexOf("|wStatus_DESC|") == 0) {
                                _lst = _lst.OrderByDescending(s => s.wStatus).ToList();
                            } else if (_sort.IndexOf("|wStatus|") == 0) {
                                _lst = _lst.OrderBy(s => s.wStatus).ToList();
                            } else if (_sort.IndexOf("|wRelatedBookingRefNo_DESC|") == 0) {
                                _lst = _lst.OrderByDescending(s => s.wRelatedBookingRefNo).ToList();
                            } else if (_sort.IndexOf("|wRelatedBookingRefNo|") == 0) {
                                _lst = _lst.OrderBy(s => s.wRelatedBookingRefNo).ToList();
                            } else if (_sort.IndexOf("|wCashTransferStatus_DESC|") == 0) {
                                _lst = _lst.OrderByDescending(s => s.wCashTransferStatus).ToList();
                            } else if (_sort.IndexOf("|wCashTransferStatus|") == 0) {
                                _lst = _lst.OrderBy(s => s.wCashTransferStatus).ToList();
                            }

                        }

                        CashTransferLstData = new DataList<GetCashTransferLstResult>(_lst);
                        UcPagerVM.RecordCount = CashTransferLstData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (__spvm != null) {
                            __spvm.ShowShortSearchPanel();
                        }
                    } else {
                        UcPagerVM.RecordCount = 0;
                        if (CashTransferLstData != null)
                            CashTransferLstData.Clear();
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }

            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private async void OnDeleteDataAsync(GetCashTransferLstResult pRecord) {
            IsBusy = true;
            try {
                bool _rtnResult = false;
                GetCashTransferLstResult _result = pRecord;
                BaseRepository _repository = new BaseRepository();
                GetTransferAllTranRp _rp = await _repository.GetTransferAllTranAsync(new GetByGUIDRt() { pGuid = _result.wTransferGUID, bIp = LoginInfo.wCurrentIp });

                if (_rp.wLst?.Length > 0) {
                    _rp.wLst.ToList().ForEach(obj => obj.wRollBackRemark = _result?.wRefNo);
                    _rtnResult = CreatePopup(typeof(PopupTransferAllTranView), "Pop_TransferAllTran", new ModelBase() { bData = new DataList<GetTransferAllTranResult>(_rp.wLst), bGuid = _result.wTransferGUID, bType = "CRMTRANSFER", bFunctionCd = FunctionCd }, true);

                    if (_rtnResult) {
                        ParamIn.bActionType = ActionType.DELETE;
                        _result.RecordState = "D";
                        _result.wCashTransferStatus = "DL";
                        _result.wUpdBy = base.UpdateUserRid ?? 0;
                        _result.wUpdDt = DateTime.Now;
                        string _rollbackRemark = _rp.wLst.Select(obj => obj.wRollBackRemark).FirstOrDefault();

                        SetCashTransferRt _rt = new SetCashTransferRt();
                        _rt.pLst = GetUpdatedCashTransferResultData(_result);
                        _rt.bMainCompNo = LoginInfo.wCompMainNo;
                        _rt.bMainCageCodeIn = LoginInfo.wCageMainCodeIn;
                        _rt.bMainCounter = LoginInfo.wCounterMain;
                        _rt.pCompNo = LoginInfo.wCompNo;
                        _rt.bCageCodeIn = LoginInfo.wCageCodeIn;
                        _rt.pAuthBy = UpdateAuthRid ?? 0;
                        _rt.pType = "CRMTRANSFER";
                        _rt.pRemark = _rollbackRemark;
                        _rt.bNonceToken = __nonceGuid;
                        _rt.bIp = LoginInfo.wCurrentIp;

                        SetCashTransferRp _u = await Task.Factory.StartNew(() => __repository.SetCashTransfer(_rt));

                        if (!_u.msg.Equals("OK")) {
                            ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Cash Transfer", ParamIn.bActionType.ToString(), _rp.msg));
                        } else {
                            ShowMessage(DialogType.Information, Lang.global_msgDelSuccess);
                            GetFilterResult(false);
                            __ucPagerVM.PageNum = 1;
                        }
                    }
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Cash Transfer Delete", _ex.Message));
            } finally {
                IsBusy = false;
            }
        }
        #endregion ASYNC CALLS

        #region PRIVATE FUNCTIONS
        private void EditCashTransfer(object pRecord) {
            GetCashTransferLstResult _rec = pRecord as GetCashTransferLstResult;
            ModelBase _param = new ModelBase() { bRowID = _rec.RowID, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.CASHTRANSFERDTL };
            CreatePopup(typeof(CashTransferDtlView), "", _param, true, ActionType.UPDATE);
            GetFilterResult(false);
            LoadData();
        }

        private void GetFilterResult(bool pIsInit) {
            __refNoKey = null;
            __outAgentCodeInKey = null;
            __statusKey = null;
            __dateKey = null;
            __counterRidXMLKeys = new List<MultipleSelection<long>>();

            if (!pIsInit) {
                __refNoKey = __spvm.wText1;
                __outAgentCodeInKey = __spvm.UcAgentCodeVM.wAgentCodeIn;
                __statusKey = __spvm.UcList1VM.Key;

                if (SearchPanelVM.UcDateVM.wDate != null)
                    __dateKey = SearchPanelVM.UcDateVM.wDate.Value.Date;

                SearchPanelVM.UcList2VM.ItemList.Where(item => item.IsSelected).Foreach(item => { __counterRidXMLKeys.Add(new MultipleSelection<long>() { SelectionItem = long.Parse(item.Key) }); });
            }
        }

        private void LoadStatus() {
            try {
                DataList<Option> _statusLst = new DataList<Option>(LookupLst.Get("CASH_TRANSFER_STATUS"));
                StatusLst = _statusLst;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void LoadServiceCounter() {
            var _list = new ObservableCollection<Option>();
            _list.AddRange(SysInfo.mServiceCounter?.Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() }));

            ServiceCounterLst = _list;
        }
        private void RemoveCashTransfer(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
            }
        }

        private SetCashTransferResult[] GetUpdatedCashTransferResultData(GetCashTransferLstResult pRecord) {
            SetCashTransferResult[] _cashTransferDataLst = new SetCashTransferResult[] {new SetCashTransferResult() {
                RowID = pRecord.RowID,
                wRefNo = pRecord.wRefNo,
                wInCounterRid = pRecord.wInCounterRid,
                wInAgentCodeIn = pRecord.wInAgentCodeIn,
                wOutAgentCodeIn = pRecord.wOutAgentCodeIn,
                wIsAuthorized = pRecord.wIsAuthorized,
                wInCurrCd = pRecord.wInCurrCd,
                wInCurrRate = pRecord.wInCurrRate,
                wInAmount = pRecord.wInAmount,
                wOutCurrCd = pRecord.wOutCurrCd,
                wOutCurrRate = pRecord.wOutCurrRate,
                wOutAmount = pRecord.wOutAmount,
                wIsAutoAdjust = pRecord.wIsAutoAdjust,
                wTranDt = pRecord.wTranDt,
                wRollexCompNo = pRecord.wRollexCompNo,
                wDepositor = pRecord.wDepositor,
                wRemark = pRecord.wRemark,
                wStatus = pRecord.wStatus,
                wCashTransferStatus = pRecord.wCashTransferStatus,
                wTransferGUID = pRecord.wTransferGUID,
                wRelatedBookingRefNo = pRecord.wRelatedBookingRefNo,
                wUpdBy = pRecord.wUpdBy,
                wUpdDt = pRecord.wUpdDt,
                RecordState = pRecord.RecordState
            }
            };
            return _cashTransferDataLst;
        }
        #endregion PRIVATE FUNCTIONS
    }
}
