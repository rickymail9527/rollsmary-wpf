using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Place.PlaceService;
using RollsMary.Place.Service;
using RollsMary.Place.View.PopUp;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows.Controls;
using System.Windows.Input;

namespace RollsMary.Place.ViewModel {

    public class OpenTranRequestLstViewModel : ViewModelBase {
        /// <summary>
        /// Cleanup Action
        /// </summary>
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__UcPagerVM != null) {
                __UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                __UcPagerVM.Cleanup();
            }
            __spvm.Cleanup();
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<OpenTranRequestLstViewModel>(TypeKey);
            /**************************************************************/
        }

        private string __actionKey = string.Empty;
        private string __agentCodeInKey = string.Empty;
        private int? __compNoKey = 0;
        private DateTime? __curDateTimeFromKey = DateTime.MinValue;
        private DateTime? __curDateTimeToKey = DateTime.MaxValue;
        private IPlaceRepository __repository;

        private char? __statusKey = ' ';

        private ICommand __confirmCommand;
        public ICommand ConfirmCommand {
            get {
                if (__confirmCommand == null) {
                    __confirmCommand = new RelayCommand<object>((param) => ConfirmData(param));
                }
                return __confirmCommand;
            }
        }

        private ICommand __followCommand;
        public ICommand FollowCommand {
            get {
                if (__followCommand == null) {
                    __followCommand = new RelayCommand<object>((param) => FollowData(param));
                }
                return __followCommand;
            }
        }

        private DataList<GetOpenTranRequestDtlLstResult> __openTranRequestDtl;
        public DataList<GetOpenTranRequestDtlLstResult> OpenTranRequestDtl {
            get { return __openTranRequestDtl; }
            set { Set(() => OpenTranRequestDtl, ref __openTranRequestDtl, value); }
        }

        private DataList<GetOpenTranRequestLstResult> __openTranRequestLst;
        public DataList<GetOpenTranRequestLstResult> OpenTranRequestLst {
            get { return __openTranRequestLst; }
            set { Set(() => OpenTranRequestLst, ref __openTranRequestLst, value); }
        }

        private ICommand __rejectCommand;
        public ICommand RejectCommand {
            get {
                if (__rejectCommand == null) {
                    __rejectCommand = new RelayCommand<object>((param) => RejectData(param));
                }
                return __rejectCommand;
            }
        }

        private SearchPanelViewModel __spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__spvm == null) {
                    __spvm = new SearchPanelViewModel(this.FunctionCd);
                    __spvm.SearchPanelModel = new List<SearchPanelModel>();
                }

                __spvm.SearchPanelModel.Add(
                    new SearchPanelModel {
                        pName = "pAgentCodeIn",
                        pControl = SearchControl.AgentCode,
                        pSeq = 1,
                        pVisibility = true,
                        pAgentCode_Text = Lang.global_txtAgent
                    });

                __spvm.SearchPanelModel.Add(
                    new SearchPanelModel {
                        pName = "pCompNo",
                        pControl = SearchControl.Company,
                        pSeq = 2,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pCompIsShowAllCompany = true,
                        pCompIsShowCurrCode = false
                    });

                __spvm.SearchPanelModel.Add(
                    new SearchPanelModel {
                        pName = "pCurDateTime",
                        pControl = SearchControl.DateTimePeriod,
                        pSeq = 3,
                        pVisibility = true,
                        pDatePeriod_txtDatePeriod = Lang.txtDateTitle,
                        pDatePeriod_IsShowDateShift = false,
                        pDatePeriod_IsShowTime = false
                    });

                __spvm.SearchPanelModel.Add(
                    new SearchPanelModel {
                        pName = "pAction",
                        pControl = SearchControl.UcList1,
                        pSeq = 4,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ItemList = OpenTranRequestTranTypeLst.OptionsAll,
                        pUcList_ItemListName = Lang.wAction,
                        pUcList_SelectionMode = SelectionMode.Single,
                        pUcList_ShowType = UcListShowType.ListBox
                    });

                __spvm.SearchPanelModel.Add(
                    new SearchPanelModel {
                        pName = "pStatus",
                        pControl = SearchControl.UcList2,
                        pSeq = 5,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ItemList = OpenTranRequestStatusLst.OptionsAll,
                        pUcList_ItemListName = Lang.txtStatus,
                        pUcList_SelectionMode = SelectionMode.Single,
                        pUcList_ShowType = UcListShowType.ListBox
                    });

                __spvm.UcCompanyVM.wCompNo = 0;
                __spvm.UcAgentCodeVM.IsPopup = false;
                __spvm.UcAgentCodeVM.IsShowAgentRemark = false;

                return __spvm;
            }
        }

        private GetOpenTranRequestLstResult __selectedOpenTranRequestData;
        public GetOpenTranRequestLstResult SelectedOpenTranRequestData {
            get { return __selectedOpenTranRequestData; }
            set {
                Set(() => SelectedOpenTranRequestData, ref __selectedOpenTranRequestData, value);
                if (__selectedOpenTranRequestData != null) {
                    LoadOpenTranRequestDtlLst(__selectedOpenTranRequestData.RowID);
                }
            }
        }

        private UcPagerViewModel __UcPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__UcPagerVM == null) {
                    __UcPagerVM = new UcPagerViewModel();
                    __UcPagerVM.PageSize = 20;
                    __UcPagerVM.PageNum = 1;
                    __UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return __UcPagerVM;
            }
        }

        public OpenTranRequestLstViewModel(IPlaceRepository pRepository) {
            __repository = pRepository;
        }

        private void _UcPagerVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    if (SearchStr_Org != __spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadOpenTranRequestLst();
                    }

                    break;
            }
        }

        private async void ConfirmData(object param) {
            if (param == null)
                return;

            GetOpenTranRequestLstResult _item = param as GetOpenTranRequestLstResult;
            FinancialDisplayType _displayType = FinancialDisplayType.ALL;
            ObservableCollection<TransferAgentModel> _transferAgentData = new ObservableCollection<TransferAgentModel>();
            bool _isRtnResult = false;
            string _financialServiceType = string.Empty;
            string _financialActionType = string.Empty;
            string _bType = string.Empty;
            List<GetOpenTranRequestResult> _lst = new List<GetOpenTranRequestResult>();

            SelectedOpenTranRequestData = _item;

            switch (_item.wTranType) {
                case OTR_TRANTYPE.DEPOSIT:
                case OTR_TRANTYPE.WITHDRAWAL:
                case OTR_TRANTYPE.TRANSFER:
                    if (_item.wTranType == OTR_TRANTYPE.DEPOSIT && _item.wAction == OTR_ACTION.STORE) {
                        _displayType = FinancialDisplayType.CHIP_I_DEPOSIT;
                    } else if (_item.wTranType == OTR_TRANTYPE.DEPOSIT && _item.wAction == OTR_ACTION.RETURN_M) {
                        _displayType = FinancialDisplayType.CHIP_B;
                        _financialActionType = "REPAYMENT";
                        _bType = "CASHIN";
                    } else if (_item.wTranType == OTR_TRANTYPE.WITHDRAWAL) {
                        _displayType = FinancialDisplayType.CHIP_B;

                        if (_item.wAction == OTR_ACTION.RETURN_M) {
                            _financialActionType = "REPAYMENT";
                        }
                    } else if (_item.wTranType == OTR_TRANTYPE.TRANSFER) {
                        _financialServiceType = "TRANSFER";

                        if (OpenTranRequestDtl != null && OpenTranRequestDtl.Count() > 0) {
                            foreach (var q in OpenTranRequestDtl) {
                                _transferAgentData.Add(new TransferAgentModel() {
                                    wAgentCodeIn = q.wAgentCodeIn,
                                    wAgentCodeDisplay = q.wAgentCode_Display,
                                    wAgentCode = q.wAgentCode,
                                    wCName = q.wCName,
                                    wCurrCode = _item.wCurrCode,
                                    wAmount = q.wAmount
                                });
                            }
                        }
                    }

                    _isRtnResult = CreatePopup("RollsMary.Store.dll", "RollsMary.Store.View.FinancialCentreView", "FINANCIALCENTRE_RTN", new FinancialCentreModel {
                        bAgentCodeIn = _item.wAgentCodeIn,
                        pDisplayType = _displayType,
                        wCustomerRID = _item.wCustomerRid,
                        wAmount = _item.wAmount,
                        wCurrCode = _item.wCurrCode,
                        wRemark = _item.wRemark,
                        wFinancialServiceType = _financialServiceType,
                        wFinancialActionType = _financialActionType,
                        wTransferAgentData = _transferAgentData,
                        bType = _bType,
                    }, true, ActionType.INSERT, false);
                    break;

                case OTR_TRANTYPE.PAYCOMM:
                    _isRtnResult = CreatePopup("RollsMary.Settlement.dll", "RollsMary.Settlement.View.Popup.PopupPayCommOpenTranRequestView", "POPUPPAYCOMMOPENTRANREQUEST_RTN", new ModelBase() {
                        bAgentCodeIn = _item.wAgentCodeIn,
                        bActionType = ActionType.EDIT,
                        bFunctionCd = this.FunctionCd,
                        bCompNo = _item.wCompNo,
                        bCageCodeIn = _item.wCageCodeIn
                    }, true, ActionType.EDIT, false);
                    break;
            }

            if (_isRtnResult) {
                _lst.Add(Utils.CastWithPropertyNames<GetOpenTranRequestResult>(_item));
                _lst.Select(q => {
                    q.wStatus = 'C';
                    q.RecordState = "U";
                    q.wCageUpdBy = base.UpdateUserRid ?? 0;
                    q.wCageUpdDt = DateTime.UtcNow.AddHours(8);
                    return q;
                }).ToList();

                await SetOpenTranRequest(_lst);
                Run_Base_Command(CommandLst.SearchCommand);
            }
        }

        private async void FollowData(object param) {
            if (param == null)
                return;

            GetOpenTranRequestLstResult _item = param as GetOpenTranRequestLstResult;
            SelectedOpenTranRequestData = _item;
            List<GetOpenTranRequestResult> _lst = new List<GetOpenTranRequestResult>() { Utils.CastWithPropertyNames<GetOpenTranRequestResult>(_item) };

            _lst.Select(q => {
                q.wStatus = 'O';
                q.RecordState = "U";
                q.wCageUpdBy = base.UpdateUserRid ?? 0;
                q.wCageUpdDt = DateTime.UtcNow.AddHours(8);
                return q;
            }).ToList();

            await SetOpenTranRequest(_lst);
            Run_Base_Command(CommandLst.SearchCommand);
        }

        private async void LoadOpenTranRequestDtlLst(long? pRequestRid) {
            IsBusy2 = true;
            try {
                GetOpenTranRequestDtlLstRt _rt = new GetOpenTranRequestDtlLstRt() {
                    pRequestRid = pRequestRid,
                    bPageNum = 1,
                    bPageSize = Int32.MaxValue
                };
                GetOpenTranRequestDtlLstRp _rp = await __repository.GetOpenTranRequestDtlLstAsync(_rt);

                if (_rp.msg == "OK" && _rp.wRecordCount > 0) {
                    OpenTranRequestDtl = new DataList<GetOpenTranRequestDtlLstResult>(_rp.wLst);
                } else {
                    if (OpenTranRequestDtl != null) {
                        OpenTranRequestDtl.Clear();
                    }
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                IsBusy2 = false;
            }
        }

        private async void LoadOpenTranRequestLst() {
            IsBusy = true;
            try {
                GetOpenTranRequestLstRt _rt = new GetOpenTranRequestLstRt() {
                    pAgentCodeIn = __agentCodeInKey,
                    pCompNo = __compNoKey,
                    pCurDateTimeFrom = __curDateTimeFromKey,
                    pCurDateTimeTo = __curDateTimeToKey,
                    pAction = __actionKey,
                    pStatus = __statusKey,
                    bPageNum = __UcPagerVM.PageNum,
                    bPageSize = __UcPagerVM.PageSize
                };
                GetOpenTranRequestLstRp _rp = await __repository.GetOpenTranRequestLstAsync(_rt);

                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        OpenTranRequestLst = new DataList<GetOpenTranRequestLstResult>(_rp.wLst);
                        SelectedOpenTranRequestData = OpenTranRequestLst.FirstOrDefault();
                        __UcPagerVM.RecordCount = OpenTranRequestLst.Select(q => q.wRecordCount).FirstOrDefault() ?? 0;

                        if (__spvm != null) {
                            __spvm.ShowShortSearchPanel();
                        }

                        LoadOpenTranRequestDtlLst(SelectedOpenTranRequestData.RowID);
                    } else {
                        __UcPagerVM.RecordCount = 0;

                        if (OpenTranRequestLst != null) {
                            OpenTranRequestLst.Clear();
                        }
                        if (OpenTranRequestDtl != null) {
                            OpenTranRequestDtl.Clear();
                        }
                        __UcPagerVM.RecordCount = 0;
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private async void RejectData(object param) {
            if (param == null)
                return;

            bool _rtnResult = false;
            GetOpenTranRequestLstResult _item = param as GetOpenTranRequestLstResult;

            _rtnResult = CreatePopup(typeof(PopupRejectOpenTranRequestView), "", new ModelBase() { bData = _item }, true);

            if (_rtnResult) {
                SelectedOpenTranRequestData = _item;

                List<GetOpenTranRequestResult> _lst = new List<GetOpenTranRequestResult>() { Utils.CastWithPropertyNames<GetOpenTranRequestResult>(_item) };

                _lst.Select(q => {
                    q.wStatus = 'R';
                    q.RecordState = "U";
                    q.wCageUpdBy = base.UpdateUserRid ?? 0;
                    q.wCageUpdDt = DateTime.UtcNow.AddHours(8);
                    return q;
                }).ToList();

                await SetOpenTranRequest(_lst);
                Run_Base_Command(CommandLst.SearchCommand);
            }
        }

        private async Task SetOpenTranRequest(List<GetOpenTranRequestResult> pLst) {
            IsBusy = true;
            try {
                SetOpenTranRequestRt _rt = new SetOpenTranRequestRt() {
                    pLst = pLst.ToArray(),
                    bMainCompNo = LoginInfo.wCompNo
                };
                SetOpenTranRequestRp _rtn = await __repository.SetOpenTranRequestAsync(_rt);

                if (_rtn.msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        public override void Preload() {
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        public override void Run_ResetCommand() {
            __spvm?.Reset();

            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr = __spvm.GetSearchStr();
            SearchStr_Org = __spvm.GetSearchStr();
            __agentCodeInKey = __spvm.UcAgentCodeVM.wAgentCodeIn;
            __compNoKey = __spvm.UcCompanyVM.wCompNo;
            if (__spvm.UcDateTimePeriodVM.wFmDate != null) {
                __curDateTimeFromKey = __spvm.UcDateTimePeriodVM.wFmDate.Value.Date;
            } else {
                __curDateTimeFromKey = DateTime.MinValue;
            }
            if (__spvm.UcDateTimePeriodVM.wToDate != null) {
                __curDateTimeToKey = __spvm.UcDateTimePeriodVM.wToDate.Value.Date;
            } else {
                __curDateTimeToKey = DateTime.MaxValue;
            }
            __actionKey = __spvm.UcList1VM.Key;
            __statusKey = string.IsNullOrEmpty(__spvm.UcList2VM.Key) ? ' ' : char.Parse(__spvm.UcList2VM.Key);
            __UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.OPENTRANREQUESTLST;
            ModuleTitle = "OPENTRANREQUESTLST";
            TitleName = Lang.typeOPENTRANREQUESTLST_Core;
            base.Set_ViewModel();
        }
    }
}