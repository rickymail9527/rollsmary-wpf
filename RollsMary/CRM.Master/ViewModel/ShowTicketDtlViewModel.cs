using CRM.Master.MasterService;
using CRM.Master.Service;
using CRM.Master.View;
using CRM.Share.Global.OptionLst;
using CRM.Share.ViewModel;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Input;

namespace CRM.Master.ViewModel {
    public class ShowTicketDtlViewModel : ViewModelBase {
        #region CLEANUP
        public override void Cleanup() {
            if (__ucUpdatedbyVM != null) {
                __ucUpdatedbyVM.Cleanup();
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ShowTicketDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region FIELDS
        private IMasterRepository __repository;
        #endregion

        #region PROPERTY
        private UcUpdatedbyViewModel __ucUpdatedbyVM;
        public UcUpdatedbyViewModel UcUpdatedbyVM {
            get { return __ucUpdatedbyVM ?? (__ucUpdatedbyVM = new UcUpdatedbyViewModel { IsShow = false }); }
        }

        private GetShowLstResult __oldShowResult = new GetShowLstResult {
            wStatus = 'A',
            wIsExtraName = 'N',
            wIsFullDay = 'N',
            wHaveTicket = 'N',
            wVenue = "MFM",
            wShowCatCode = "ST",
            wPerformanceDt = DateTime.Today,
            wStartDt = DateTime.Today,
            wEndDt = DateTime.Today
        };
        private GetShowLstResult __showResult;
        public GetShowLstResult ShowResult {
            get {
                return __showResult ?? (__showResult = new GetShowLstResult {
                    wStatus = 'A',
                    wIsExtraName = 'N',
                    wIsFullDay = 'N',
                    wHaveTicket = 'N',
                    wVenue = "MFM",
                    wShowCatCode = "ST",
                    wPerformanceDt = DateTime.Today,
                    wStartDt = DateTime.Today,
                    wEndDt = DateTime.Today
                });
            }
            set { Set(() => ShowResult, ref __showResult, value); }
        }

        private ObservableCollection<GetShowTicketPriceByShowIDResult> __showTicketPriceLst;
        public ObservableCollection<GetShowTicketPriceByShowIDResult> ShowTicketPriceLst {
            get { return __showTicketPriceLst ?? (__showTicketPriceLst = new ObservableCollection<GetShowTicketPriceByShowIDResult>()); }
            set { Set(() => ShowTicketPriceLst, ref __showTicketPriceLst, value); }
        }

        private ObservableCollection<Option> __travelAgencyLst;
        public ObservableCollection<Option> TravelAgencyLst {
            get { return __travelAgencyLst; }
            set { Set(() => TravelAgencyLst, ref __travelAgencyLst, value); }
        }

        private ObservableCollection<Option> __regionLst;
        public ObservableCollection<Option> RegionLst {
            get { return __regionLst; }
            set { Set(() => RegionLst, ref __regionLst, value); }
        }

        private ObservableCollection<Option> __categoryLst;
        public ObservableCollection<Option> CategoryLst {
            get { return __categoryLst; }
            set { Set(() => CategoryLst, ref __categoryLst, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        private DateTime __startDateTime = DateTime.Today;
        public DateTime StartDateTime {
            get { return __startDateTime; }
            set {
                Set(() => StartDateTime, ref __startDateTime, value);
                ShowResult.wEndDt = StartDateTime;
            }
        }

        private char __isFullDay = 'N';
        public char IsFullDay {
            get { return __isFullDay; }
            set { Set(() => IsFullDay, ref __isFullDay, value); }
        }

        private char __haveTicket = 'N';
        public char HaveTicket {
            get { return __haveTicket; }
            set { Set(() => HaveTicket, ref __haveTicket, value); }
        }

        private bool __isActive = true;
        public bool IsActive {
            get { return __isActive; }
            set { Set(() => IsActive, ref __isActive, value); }
        }
        #endregion

        #region ICOMMAND
        private ICommand __addTicketPriceCommand;
        public ICommand AddTicketPriceCommand {
            get { return __addTicketPriceCommand ?? (__addTicketPriceCommand = new RelayCommand(AddTicketPrice)); }
        }

        private ICommand __editTicketPriceCommand;
        public ICommand EditTicketPriceCommand {
            get { return __editTicketPriceCommand ?? (__editTicketPriceCommand = new RelayCommand<GetShowTicketPriceByShowIDResult>(EditTicketPrice)); }
        }

        private ICommand __removeTicketPriceCommand;
        public ICommand RemoveTicketPriceCommand {
            get { return __removeTicketPriceCommand ?? (__removeTicketPriceCommand = new RelayCommand<GetShowTicketPriceByShowIDResult>(RemoveTicketPrice)); }
        }
        #endregion

        #region CONSTRUCTOR
        public ShowTicketDtlViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.SHOWTICKETDTL;
            ModuleTitle = "SHOWTICKETDTL";
            TitleName = Lang.wShowTicketPrice;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.ResetCommand, false);

            this.OnLoaded();
        }

        private async void OnLoaded() {
            this.IsBusy = true;

            await this.LoadDropDownData();

            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                __oldShowResult = (GetShowLstResult)RollsMary.Share.Utils.CloneObject(ParamIn.bData);

                if (__oldShowResult != null) {
                    await this.LoadShowTicketPrice(__oldShowResult.RowID);

                    StartDateTime = __oldShowResult.wStartDt;
                    IsFullDay = __oldShowResult.wIsFullDay;
                    HaveTicket = __oldShowResult.wHaveTicket;

                    ShowResult = new GetShowLstResult {
                        RowID = __oldShowResult.RowID,
                        wShowName = __oldShowResult.wShowName,
                        wStartDt = __oldShowResult.wStartDt,
                        wEndDt = __oldShowResult.wEndDt,
                        wShowContent = __oldShowResult.wShowContent,
                        wCrtDt = __oldShowResult.wCrtDt,
                        wPerformanceDt = __oldShowResult.wPerformanceDt,
                        wSeqNo = __oldShowResult.wSeqNo,
                        wVenue = __oldShowResult.wVenue,
                        wIsFullDay = __oldShowResult.wIsFullDay,
                        wIsExtraName = __oldShowResult.wIsExtraName,
                        wPerformanceArea = __oldShowResult.wPerformanceArea,
                        wSupplier = __oldShowResult.wSupplier,
                        wStatus = __oldShowResult.wStatus,
                        wShowCatCode = __oldShowResult.wShowCatCode,
                        wHaveTicket = __oldShowResult.wHaveTicket,
                        wSupplierName = __oldShowResult.wSupplierName,
                        wCrtBy = __oldShowResult.wCrtBy,
                        wCreatedByCName = __oldShowResult.wCreatedByCName,
                        wUpdDt = __oldShowResult.wUpdDt,
                        wUpdBy = __oldShowResult.wUpdBy,
                        wUpdByCName = __oldShowResult.wUpdByCName,
                    };

                    UcUpdatedbyVM.IsShow = true;
                    UcUpdatedbyVM.wCreateDate = __oldShowResult.wCrtDt;
                    UcUpdatedbyVM.wCreatedByCName = __oldShowResult.wCreatedByCName;
                    UcUpdatedbyVM.wUpdDt = __oldShowResult.wUpdDt;
                    UcUpdatedbyVM.wUpdByCName = __oldShowResult.wUpdByCName;

                    this.IsActive = __oldShowResult.wStatus == 'A';

                    if (!this.IsActive) {
                        Set_CommandEnable(CommandLst.SaveCommand, false);
                    }
                }
            }

            this.IsBusy = false;

            base.Preload();
        }

        public override bool Before_SaveCommand() {
            if ((string.IsNullOrWhiteSpace(ShowResult.wShowName))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wName));
                return false;
            } else if (StartDateTime == DateTime.MinValue) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wStartSellingDate));
                return false;
            } else if (ShowResult.wEndDt == DateTime.MinValue) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wwEndSellingDate));
                return false;
            } else if ((string.IsNullOrWhiteSpace(ShowResult.wVenue))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wVenue));
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override async void Run_SaveCommand() {
            if (!this.IsBusy) {
                try {
                    var pUpdBy = base.UpdateUserRid ?? 0;
                    // 如果沒有經手人，拋出異常
                    if (pUpdBy <= 0)
                        throw new ArgumentException(Lang.global_msgMissActionCode);

                    this.IsBusy = true;

                    var _rt = new SetShowRt {
                        bActionType = ParamIn.bActionType.ToString()[0],
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp
                    };
                    _rt.pLst = new[] {
                        new SetShowResult {
                            RowID = ShowResult.RowID,
                            wName = ShowResult.wShowName,
                            wVenue = ShowResult.wVenue,
                            wContent = ShowResult.wShowContent.IsNull(string.Empty),
                            wStartDate = StartDateTime,
                            wEndDate = ShowResult.wEndDt,
                            wIsExtraName = ShowResult.wIsExtraName,
                            wPerformanceArea = ShowResult.wPerformanceArea.IsNull(string.Empty),
                            wSupplier = ShowResult.wSupplier,
                            wIsFullDay = IsFullDay,
                            wHaveTicket = HaveTicket,
                            wPerformanceDt = ShowResult.wPerformanceDt,
                            wSeqNo = ShowResult.wSeqNo,
                            wShowCatCode = ShowResult.wShowCatCode,
                            wStatus = ShowResult.wStatus,
                            wUpdBy = pUpdBy
                        }
                    };

                    var _rp = await Task.Run(() => __repository.SetShow(_rt, ParamIn.bActionType));
                    if (_rp.msg != "OK") {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "ShowTicket", ParamIn.bActionType.ToString(), _rp.msg));
                    } else {
                        ShowResult.RowID = _rp.wLst?.FirstOrDefault()?.RowID ?? 0;

                        __oldShowResult = (GetShowLstResult)RollsMary.Share.Utils.CloneObject(ShowResult);
                        __oldShowResult.wStartDt = StartDateTime;
                        __oldShowResult.wIsFullDay = IsFullDay;
                        __oldShowResult.wHaveTicket = HaveTicket;

                        this.IsActive = ShowResult.wStatus == 'A';

                        if (!this.IsActive) {
                            Set_CommandEnable(CommandLst.SaveCommand, false);
                        }

                        ParamIn.bActionType = ActionType.UPDATE;

                        ShowMessage(DialogType.Information, string.Format("{0} {1} - {2}", "ShowTicket", ParamIn.bActionType.ToString(), Lang.Msg_SaveSuccess));
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "ShowTicket", ParamIn.bActionType.ToString(), e.Message));
                } finally {
                    this.IsBusy = false;
                }
            }
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                IsDirty = CompareTicketPriceDtl();
            }

            bool result = base.Before_CloseCommand();

            if (!result) {
                Run_Base_Command(CommandLst.SaveCommand);
            }

            return result;
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteShowTicketPrice(pParam.bData as GetShowTicketPriceByShowIDResult);
        }
        #endregion

        #region LOAD DATA
        private async Task LoadDropDownData() {
            try {
                ObservableCollection<Option> _statusLst = null;
                ObservableCollection<Option> _regionLst = null;
                ObservableCollection<Option> _categoryLst = null;
                ObservableCollection<Option> _travelAgencyLst = null;

                await Task.Run(() => {
                    Parallel.Invoke(
                        () => _statusLst = Helper.Utils.GetLookupList("COMMON_STATUS"),
                        () => _regionLst = Helper.Utils.GetLookupList("REGION"),
                        () => _categoryLst = Helper.Utils.GetLookupList("SHOW_CATEGORY"),
                        () => _travelAgencyLst = Share.Global.OptionLst.TravelAgencyLst.GetShowTicketTravelAgencyLst());
                });

                this.StatusLst = _statusLst;
                this.RegionLst = _regionLst;
                this.CategoryLst = _categoryLst;
                this.TravelAgencyLst = _travelAgencyLst;
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private async Task LoadShowTicketPrice(long pShowRID) {
            try {
                var _rt = new GetShowTicketPriceByShowIDRt() {
                    pShowID = pShowRID,
                    pLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };

                var _rp = await Task.Run(() => __repository.GetShowTicketPriceByShowID(_rt));
                if (_rp.msg == "OK") {
                    ShowTicketPriceLst.Clear();
                    ShowTicketPriceLst.AddRange(_rp.wLst);
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }
        #endregion

        #region PRIVATE FUNCTION
        private async void AddTicketPrice() {
            if (ShowResult.RowID == 0) {
                ShowMessage(DialogType.Information, Lang.msg_saveBookingFirst);
            } else {
                var _param = new ModelBase() {
                    bRowID = 0,
                    bData = new GetShowTicketPriceByShowIDResult {
                        wShowRid = ShowResult.RowID
                    },
                    bActionType = ActionType.INSERT,
                    bFunctionCd = ViewModelCode.SHOWTICKETPRICEDTL
                };
                CreatePopup(typeof(ShowTicketPriceDtlView), string.Empty, _param, true, ActionType.UPDATE);

                await this.LoadShowTicketPrice(ShowResult.RowID);
            }
        }

        private async void EditTicketPrice(GetShowTicketPriceByShowIDResult result) {
            var _param = new ModelBase() {
                bRowID = result.RowID,
                bData = result,
                bActionType = ActionType.UPDATE,
                bFunctionCd = ViewModelCode.SHOWTICKETPRICEDTL
            };
            CreatePopup(typeof(ShowTicketPriceDtlView), string.Empty, _param, true, ActionType.UPDATE);

            await this.LoadShowTicketPrice(ShowResult.RowID);
        }

        private void RemoveTicketPrice(GetShowTicketPriceByShowIDResult result) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("UPDATE", new ModelBase() { bData = result }, "SHOWTICKETPRICEDTL");
            }
        }

        private async void OnDeleteShowTicketPrice(GetShowTicketPriceByShowIDResult result) {
            try {
                // Check經手人，如果沒有，提示經手人錯誤
                long pUpdBy = base.UpdateUserRid.GetValueOrDefault(0);
                if (pUpdBy <= 0)
                    throw new ArgumentException(Lang.global_msgMissActionCode);

                this.IsBusy = true;

                var _rt = new SetShowTicketPriceRt {
                    bActionType = 'D',
                    bNonceToken = Guid.NewGuid().ToString(),
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bIp = LoginInfo.wCurrentIp
                };
                _rt.pLst = new[] {
                    new SetShowTicketPriceResult {
                        RowID = result.RowID,
                        wShowRid = ShowResult.RowID,
                        wAmount = result.wAmount,
                        wCost = result.wCost,
                        wCurrCode = result.wCurrCode,
                        wSeqNo = result.wSeqNo,
                        wTicketType = result.wTicketType,
                        wUpdBy = pUpdBy
                    }
                };

                var _rp = await Task.Run(() => __repository.SetShowTicketPrice(_rt, ActionType.DELETE));
                if (_rp.msg != "OK") {
                    ShowMessage(DialogType.Error, _rp.msg);
                } else {
                    await this.LoadShowTicketPrice(ShowResult.RowID);
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, e.Message);
            } finally {
                IsBusy = false;
            }
        }

        private bool CompareTicketPriceDtl() {
            if (__oldShowResult.wShowContent != ShowResult.wShowContent)
                return true;
            else if (__oldShowResult.wEndDt != ShowResult.wEndDt)
                return true;
            else if (__oldShowResult.wIsExtraName != ShowResult.wIsExtraName)
                return true;
            else if (__oldShowResult.wPerformanceArea != ShowResult.wPerformanceArea)
                return true;
            else if (__oldShowResult.wSupplier != ShowResult.wSupplier)
                return true;
            else if (__oldShowResult.wIsFullDay != IsFullDay)
                return true;
            else if (__oldShowResult.wHaveTicket != HaveTicket)
                return true;
            else if (__oldShowResult.wShowName != ShowResult.wShowName)
                return true;
            else if (__oldShowResult.wPerformanceDt != ShowResult.wPerformanceDt)
                return true;
            else if (__oldShowResult.wSeqNo != ShowResult.wSeqNo)
                return true;
            else if (__oldShowResult.wShowCatCode != ShowResult.wShowCatCode)
                return true;
            else if (__oldShowResult.wStartDt != StartDateTime)
                return true;
            else if (__oldShowResult.wStatus != ShowResult.wStatus)
                return true;
            else if (__oldShowResult.wVenue != ShowResult.wVenue)
                return true;

            return false;
        }
        #endregion
    }
}