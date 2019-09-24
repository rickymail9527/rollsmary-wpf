using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Marketing.MarketingService;
using RollsMary.Marketing.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Marketing.ViewModel.Popup {

    public class PopUpMDAgentOtherInfoViewModel : ViewModelBase {


        public override void Cleanup() {

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopUpMDAgentOtherInfoViewModel>(TypeKey);
        }

        #region private properties

        private IMarketingRepository __repositoryDb;


        #endregion

        #region Constructor
        public PopUpMDAgentOtherInfoViewModel(IMarketingRepository pRepository) {
            __repositoryDb = pRepository;
        }
        #endregion

        #region properties


        private List<Share.Models.Option> _MDCompLst = new List<Share.Models.Option>();
        public List<Share.Models.Option> MDCompLst {
            get {

                return _MDCompLst;
            }
            set { Set(() => MDCompLst, ref _MDCompLst, value); }
        }

        public List<Option> YearLstResult {
            get {
                return MDYearLst.Options;
            }
        }


        public List<Option> MonthLstResult {
            get {
                return MonthLst.Options;
            }
        }

        private string _OtherCasino = string.Empty;
        public string OtherCasino {
            get {

                return _OtherCasino;
            }
            set { Set(() => OtherCasino, ref _OtherCasino, value); }
        }

        private string _OtherComp = string.Empty;
        public string OtherComp {
            get {

                return _OtherComp;
            }
            set {
                Set(() => OtherComp, ref _OtherComp, value);
                if (OtherComp == "OTHER") {
                    wIsOther = false;
                } else {
                    OtherCasino = "";
                    wIsOther = true;
                }
                RaisePropertyChanged("wIsOther");

            }
        }

        private bool _wIsOther = false;
        public bool wIsOther {
            get {

                return _wIsOther;
            }
            set {
                Set(() => wIsOther, ref _wIsOther, value);

            }
        }

        private string _UpdDt;
        public string UpdDt {
            get {

                return _UpdDt;
            }
            set {
                Set(() => UpdDt, ref _UpdDt, value);

            }
        }






        private GetEAgentMDOtherInfoResult _GetEAgentMDOtherInfoRst;
        public GetEAgentMDOtherInfoResult GetEAgentMDOtherInfoRst {
            get {
                if (_GetEAgentMDOtherInfoRst == null)
                    _GetEAgentMDOtherInfoRst = new GetEAgentMDOtherInfoResult();

                return _GetEAgentMDOtherInfoRst;
            }
            set {
                Set(() => GetEAgentMDOtherInfoRst, ref _GetEAgentMDOtherInfoRst, value);
            }
        }

        #endregion

        #region command
        private RelayCommand __SubmitCommand;
        public RelayCommand SubmitCommand {
            get {
                return __SubmitCommand ??
                       (__SubmitCommand =
                           new RelayCommand(() => SubmitData())
                       );
            }
        }

        private RelayCommand __CancelCommand;
        public RelayCommand CancelCommand {
            get {
                return __CancelCommand ??
                       (__CancelCommand =
                           new RelayCommand(() => PopupClose(false))
                       );
            }
        }


        #endregion

        #region public function
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.POPUPMDAGENTOTHERINFO;
            ModuleTitle = "";
            this.TitleName = "";
            base.Set_ViewModel();
        }

        public override void Preload() {
            if (MDCompLst.Count == 0) {
                MDCompLst.Add(new Option() {
                    Key = "",
                    Title = ""
                });
                foreach (var item in SysInfo.mLookup.Where(x => x.wType == "MDCOMP" && x.wCode != "OTHER").OrderBy(x => x.wSeqNo)) {
                    MDCompLst.Add(new Option() {
                        Key = item.wCode,
                        Title = item.wTitle
                    });
                }
                RaisePropertyChanged("MDCompLst");
            }




            LoadData();
            base.Preload();
        }

        #endregion

        #region private function


        private async void LoadData() {
            try {
                IsBusy = true;
                if (ParamIn != null) {

                    if (ParamIn.bActionType == ActionType.UPDATE || ParamIn.bActionType == ActionType.INSERT) {
                        GetEAgentMDOtherInfoResult _model = (GetEAgentMDOtherInfoResult)ParamIn.bData;
                        OtherComp = _model.wOtherComp;
                        OtherCasino = _model.wOtherCasino;
                        GetEAgentMDOtherInfoRst.RowID = _model.RowID;
                        GetEAgentMDOtherInfoRst.wRefRID = _model.wRefRID;
                        GetEAgentMDOtherInfoRst.wFromYear = _model.wToYear;
                        GetEAgentMDOtherInfoRst.wToMonth = _model.wToMonth;
                        GetEAgentMDOtherInfoRst.wToYear = _model.wFromYear;
                        GetEAgentMDOtherInfoRst.wFromMonth = _model.wFromMonth;
                        GetEAgentMDOtherInfoRst.wCategory = _model.wCategory;
                        GetEAgentMDOtherInfoRst.wSeq = _model.wSeq;
                        GetEAgentMDOtherInfoRst.wStartDateTime = _model.wStartDateTime;
                        GetEAgentMDOtherInfoRst.wEndDateTime = _model.wEndDateTime;
                        GetEAgentMDOtherInfoRst.wOtherComp = _model.wOtherComp;
                        GetEAgentMDOtherInfoRst.wAgentCode = _model.wAgentCode;
                        GetEAgentMDOtherInfoRst.wOperateTopAmt = _model.wOperateTopAmt;
                        GetEAgentMDOtherInfoRst.wOperateAvgAmt = _model.wOperateAvgAmt;
                        GetEAgentMDOtherInfoRst.wCurrCode = _model.wCurrCode;
                        GetEAgentMDOtherInfoRst.wRollingMonthAmt = _model.wRollingMonthAmt;
                        GetEAgentMDOtherInfoRst.wDetailRemark = _model.wDetailRemark;
                        GetEAgentMDOtherInfoRst.wDetailValue = _model.wDetailValue;
                        GetEAgentMDOtherInfoRst.wCreditAmt = _model.wCreditAmt;
                        GetEAgentMDOtherInfoRst.wOutstandingAmt = _model.wOutstandingAmt;
                        GetEAgentMDOtherInfoRst.wCreditDay = _model.wCreditDay;
                        GetEAgentMDOtherInfoRst.wCreditDate = _model.wCreditDate;
                        GetEAgentMDOtherInfoRst.wCreditItem = _model.wCreditItem;
                        GetEAgentMDOtherInfoRst.wFollowBy = _model.wFollowBy;
                        GetEAgentMDOtherInfoRst.wCurrCName = _model.wCurrCName;
                        GetEAgentMDOtherInfoRst.wFollowByName = _model.wFollowByName;
                        GetEAgentMDOtherInfoRst.wOtherCasino = _model.wOtherCasino;
                        GetEAgentMDOtherInfoRst.wCapitalAmt = _model.wCapitalAmt;
                        GetEAgentMDOtherInfoRst.RecordState = _model.RecordState;
                        GetEAgentMDOtherInfoRst.wUpdBy = _model.wUpdBy;
                        GetEAgentMDOtherInfoRst.wRemark = _model.wRemark;
                        GetEAgentMDOtherInfoRst.wUpdDt = _model.wUpdDt;
                        GetEAgentMDOtherInfoRst.wUpdCName = _model.wUpdCName;
                        UpdDt = ParamIn.bActionType == ActionType.INSERT ? "" : _model.wUpdDt.ToString("yyyy-MM-dd hh:mm:ss");


                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError);
                }

            } catch (Exception) {

                throw;

            } finally {
                IsBusy = false;
            }
        }

        private void SubmitData() {
            try {
                IsBusy = true;
                if (ParamIn != null) {

                    if (string.IsNullOrEmpty(OtherComp)) {
                        ShowMessage(DialogType.Caution, Lang.global_msgFail + "\r\n" + Lang.statusPlsSelect + Lang.global_txtVIPRoom);
                        return;
                    }
                    //if (string.IsNullOrEmpty(GetEAgentMDCompInfoRst.wBusinessType)) {
                    //    ShowMessage(DialogType.Caution, Lang.global_msgFail + "\r\n" + Lang.statusPlsSelect + Lang.txtJobType);
                    //    return;
                    //}

                    //  List<GetEAgentMDCompInfoResult> _CompLst = new List<GetEAgentMDCompInfoResult>();
                    if (ParamIn.bActionType == ActionType.INSERT) {
                        GetEAgentMDOtherInfoRst.wRefRID = ParamIn.bRowID;
                        GetEAgentMDOtherInfoRst.RecordState = "I";
                    } else if (ParamIn.bActionType == ActionType.UPDATE) {
                        GetEAgentMDOtherInfoResult _model = (GetEAgentMDOtherInfoResult)ParamIn.bData;
                        if (_model.RecordState == "N") {
                            GetEAgentMDOtherInfoRst.RowID = _model.RowID;
                            GetEAgentMDOtherInfoRst.wRefRID = _model.wRefRID;
                            GetEAgentMDOtherInfoRst.RecordState = "U";
                        }
                    }
                    GetEAgentMDOtherInfoRst.wOtherComp = OtherComp;
                    GetEAgentMDOtherInfoRst.wOtherCasino = OtherCasino;
                    if (GetEAgentMDOtherInfoRst != null && ParamIn.bActionType == ActionType.INSERT) {
                        ParamOut = new ModelBase() { bData = GetEAgentMDOtherInfoRst, bActionType = ActionType.INSERT };
                        Run_CloseCommand(PopupResultType.Success);
                    } else if (GetEAgentMDOtherInfoRst != null && ParamIn.bActionType == ActionType.UPDATE) {
                        ParamOut = new ModelBase() { bData = GetEAgentMDOtherInfoRst, bActionType = ActionType.UPDATE };
                        Run_CloseCommand(PopupResultType.Success);
                    }
                } else {
                    Run_CloseCommand(PopupResultType.Cancel);
                }

            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }
        #endregion
    }
}
