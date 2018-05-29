
using RollsMary.Base.Model;
using RollsMary.Rolling.RollingService;
using RollsMary.Rolling.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper.Converters;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;

namespace RollsMary.Rolling.ViewModel.Popup {
    public class PopupRollingCenterLeaveViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupRollingCenterLeaveViewModel>(TypeKey);
        }

        private RollingRepository _repository = new RollingRepository();
        private long? __UpdateAuthRid;


        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.POPROLLINGOUTSIDE;
            this.TitleName = Lang.txtOutSite;

            //TitleName = Lang.txtContactRecord;
            base.Set_ViewModel();
        }

        public override void Preload() {

            __PageAgentCodeIn = (((RollingTranModel)ParamIn).wAgentCodeIn);

            wRollingKey = (((RollingTranModel)ParamIn).wRollingKey);
            wAgentCodeIn = (((RollingTranModel)ParamIn).wAgentCodeIn);
            wTranNo = (((RollingTranModel)ParamIn).wTranNo);
            wAgentCardCodeDisplay = (((RollingTranModel)ParamIn).wAgentCardCodeDisplay);
            wAgentCName = (((RollingTranModel)ParamIn).wCName);
            __wAgentCode_Display = (((RollingTranModel)ParamIn).wAgentCode_Display);
            __wAgentCode = (((RollingTranModel)ParamIn).wAgentCode);
            __wshowType = (((RollingTranModel)ParamIn).wShowType);
            __wCurrCode = (((RollingTranModel)ParamIn).wCurrCode);
            __CName = (((RollingTranModel)ParamIn).wCName);


            //GetAgentIOUList(wAgentCodeIn, ((RollingTranModel)ParamIn).wRareType, __wCurrCode, ((RollingTranModel)ParamIn).wUsedIOU);
            LoadICR(((RollingTranModel)ParamIn).wBatchGuid);
            Load_IOUOutstandingByAgent(wAgentCodeIn, ((RollingTranModel)ParamIn).bCompNo, LoginInfo.wCompLocationGrp, __wCurrCode, ((RollingTranModel)ParamIn).wUsedIOU);
            //GetAgentIOUList("1000010180", 'D', "HKD", ((RollingTranModel)ParamIn).wUsedIOU);
            base.Preload();
        }

        public override bool Before_SaveCommand() {


            if (wTableCheckOutAmt == null || wTips == null) {
                ShowMessage(DialogType.Caution, Lang.global_msgMissData);
                return false;
            }



            if ((wChipCardAmt + wDrawCashAmt + wReturnMAmt) != wTableCheckOutAmt) {
                ShowMessage(DialogType.Caution, Lang.global_msgInfoNotEqualRollSource);
                return false;
            }

            if (wAvaliableAmt != 0) {
                ShowMessage(DialogType.Caution, Lang.txtMsgMustBeZero);
                return false;

            }



            return base.Before_SaveCommand();
        }
        public override void Run_SaveCommand() {

            SaveData();
            base.Run_SaveCommand();

        }

        #region Data Binding
        private string __wshowType;
        private string __wAgentCode;
        private string __wAgentCode_Display;
        private string __wCurrCode;
        private string __CName;

        private string _wAgentCodeIn;
        private string _wTranNo;
        private string _wAgentCardCodeDisplay;
        private string _wRollTranStatus;
        private decimal _wRollingKey = 0;
        private decimal? _wTableCheckOutAmt = null;
        private decimal? _wTips = null;

        public string wAgentCodeIn {
            get { return _wAgentCodeIn; }
            set {
                Set(() => wAgentCodeIn, ref _wAgentCodeIn, value);
            }
        }

        public string wTranNo {
            get { return _wTranNo; }
            set {
                Set(() => wTranNo, ref _wTranNo, value);
            }
        }

        public string wAgentCardCodeDisplay {
            get { return _wAgentCardCodeDisplay; }
            set {
                Set(() => wAgentCardCodeDisplay, ref _wAgentCardCodeDisplay, value);
            }
        }

        public string wRollTranStatus {
            get { return _wRollTranStatus; }
            set {
                Set(() => wRollTranStatus, ref _wRollTranStatus, value);
            }
        }

        public decimal wRollingKey {
            get { return _wRollingKey; }
            set {
                Set(() => wRollingKey, ref _wRollingKey, value);
                RaisePropertyChanged("wWinLoss");
            }
        }

        public decimal? wTableCheckOutAmt {
            get { return _wTableCheckOutAmt; }
            set {
                if (value < 0 || value == null) {
                    value = 0;
                }
                Set(() => wTableCheckOutAmt, ref _wTableCheckOutAmt, value);
                SetBalance();
                RaisePropertyChanged("wWinLoss");
            }
        }

        public decimal? wTips {
            get { return _wTips; }
            set {
                if (value < 0 || value == null) {
                    value = 0;
                }
                Set(() => wTips, ref _wTips, value);
                RaisePropertyChanged("wWinLoss");
            }
        }

        public decimal? wWinLoss {
            get { return wTableCheckOutAmt - wRollingKey + wTips; }
            set { }
        }




        private decimal _wCheckOutCashAmt = 0;
        public decimal wCheckOutCashAmt {
            get { return _wCheckOutCashAmt; }
            set {
                Set(() => wCheckOutCashAmt, ref _wCheckOutCashAmt, value);
                SetTableCheckOutAmt();

            }
        }

        private decimal _wCheckOutChipAmt = 0;
        public decimal wCheckOutChipAmt {
            get { return _wCheckOutChipAmt; }
            set {
                Set(() => wCheckOutChipAmt, ref _wCheckOutChipAmt, value);
                SetTableCheckOutAmt();
            }
        }

        private decimal _wChipCardAmt = 0;
        public decimal wChipCardAmt {
            get { return _wChipCardAmt; }
            set {
                Set(() => wChipCardAmt, ref _wChipCardAmt, value);
                SetBalance();
            }
        }



        private decimal _wReturnMAmt = 0;
        public decimal wReturnMAmt {
            get { return _wReturnMAmt; }
            set {
                Set(() => wReturnMAmt, ref _wReturnMAmt, value);
                SetBalance();
            }
        }

        private decimal _wDrawCashAmt = 0;
        public decimal wDrawCashAmt {
            get { return _wDrawCashAmt; }
            set {
                Set(() => wDrawCashAmt, ref _wDrawCashAmt, value);
                SetBalance();
            }
        }

        private decimal? _wAvaliableAmt = 0;
        public decimal? wAvaliableAmt {
            get { return _wAvaliableAmt; }
            set { Set(() => wAvaliableAmt, ref _wAvaliableAmt, value); }
        }

        private decimal? _wPenaltyAmt = 0;
        public decimal? wPenaltyAmt {
            get { return _wPenaltyAmt; }
            set {
                Set(() => wPenaltyAmt, ref _wPenaltyAmt, value);

                SetBalance();
            }
        }


        public string wAgentCName {
            get { return __CName; }
            set { Set(() => wAgentCName, ref __CName, value); }
        }

        //private List<GetRollingCentreAgentIOUResult> _IOULst_Using;
        //public List<GetRollingCentreAgentIOUResult> IOULst_Using {
        //    get { return _IOULst_Using; }
        //    set { Set(() => IOULst_Using, ref _IOULst_Using, value); }
        //}

        //private List<GetRollingCentreAgentIOUResult> _OtherIOULst;
        //public List<GetRollingCentreAgentIOUResult> OtherIOULst {
        //    get { return _OtherIOULst; }
        //    set { Set(() => OtherIOULst, ref _OtherIOULst, value); }
        //}

        private ObservableCollection<GetIOUOutstandingByAgentResult> _IOULst_Using;
        public ObservableCollection<GetIOUOutstandingByAgentResult> IOULst_Using {
            get {
                return _IOULst_Using;
            }
            set {
                Set(() => IOULst_Using, ref _IOULst_Using, value);
                //RaisePropertyChanged("wTllRtnAmt");
                //RaisePropertyChanged("wTllRtmPenalty");
            }
        }

        private ObservableCollection<GetIOUOutstandingByAgentResult> _OtherIOULst;
        public ObservableCollection<GetIOUOutstandingByAgentResult> OtherIOULst {
            get {
                return _OtherIOULst;
            }
            set {
                Set(() => OtherIOULst, ref _OtherIOULst, value);
                //RaisePropertyChanged("wTllRtnAmt");
                //RaisePropertyChanged("wTllRtmPenalty");
            }
        }

        private List<GetRollingCenterSourceHistoryICR_RollingCardResult> _GetRollingCenterLst_CHIPI;
        public List<GetRollingCenterSourceHistoryICR_RollingCardResult> GetRollingCenterLst_CHIPI {
            get {
                if (_GetRollingCenterLst_CHIPI == null)
                    _GetRollingCenterLst_CHIPI = new List<GetRollingCenterSourceHistoryICR_RollingCardResult>();
                return _GetRollingCenterLst_CHIPI;
            }
            set {
                Set(() => GetRollingCenterLst_CHIPI, ref _GetRollingCenterLst_CHIPI, value);
            }

        }
        #endregion

        #region Function


        private async void SaveData() {
            IsBusy = true;
            try {
                List<Share.Models.RollingCentreCheckOutModel> _RollingXML;
                List<Share.Models.RollingCentreCheckOut_TransferModel> _TransferXML;
                #region SetXML
                _RollingXML = new List<Share.Models.RollingCentreCheckOutModel>() {
                    new Share.Models.RollingCentreCheckOutModel() {
                        wBatchGuid = ((RollingTranModel)ParamIn).wBatchGuid,
                        wCompNo = LoginInfo.wCompNo,
                        wCageCodeIn = LoginInfo.wCageCodeIn,
                        wCounter = LoginInfo.wCounter,
                        wRollTranNo = wTranNo,
                        wAgentCodeIn = wAgentCodeIn,
                        wUpdBy = base.UpdateUserRid ?? 0,
                        wAuthBy = 0,
                        wOutDateTime = DateTime.UtcNow.AddHours(8),
                        wTableCheckOutAmt = wTableCheckOutAmt??0,
                        wTips = wTips??0,
                        wWinLoss = wWinLoss??0,
                        wChip = wCheckOutChipAmt,
                        wCashChip = wCheckOutCashAmt,
                        wCurrCode = __wCurrCode
                    }
                };



                _TransferXML = new List<Share.Models.RollingCentreCheckOut_TransferModel>();

                if (wChipCardAmt > 0)
                    _TransferXML.Add(new RollingCentreCheckOut_TransferModel {
                        wAgentCodeIn = wAgentCodeIn,
                        wType = "CHIP_B",
                        wAmount = wChipCardAmt,
                        wPenalty = 0,
                        wRefNo = "",
                        wRefRID = 0,
                        wCurrCode = __wCurrCode
                    });

                if (wDrawCashAmt > 0)
                    _TransferXML.Add(new RollingCentreCheckOut_TransferModel {
                        wAgentCodeIn = wAgentCodeIn,
                        wType = "CASH",
                        wAmount = wDrawCashAmt,
                        wPenalty = 0,
                        wRefNo = "",
                        wRefRID = 0,
                        wCurrCode = __wCurrCode
                    });

                if (GetRollingCenterLst_CHIPI.Count > 0) {
                    foreach (var item in GetRollingCenterLst_CHIPI) {
                        _TransferXML.Add(new RollingCentreCheckOut_TransferModel {
                            wAgentCodeIn = wAgentCodeIn,
                            wType = "CHIP_I",
                            wAmount = item.wICRAmount,
                            wPenalty = 0,
                            wRefNo = item.wICRRefNo,
                            wRefRID = 0,
                            wCurrCode = item.wCurrCode
                        });
                    }
                }

                if (IOULst_Using != null) {
                    if (IOULst_Using.Where(x => x.wInputIOURtnAmt > 0 || x.wInputPenaltyRtnAmt > 0).Any()) {
                        foreach (var item in IOULst_Using.Where(x => x.wInputIOURtnAmt > 0 || x.wInputPenaltyRtnAmt > 0)) {
                            _TransferXML.Add(new RollingCentreCheckOut_TransferModel {
                                wAgentCodeIn = wAgentCodeIn,
                                wType = "IOU",
                                wAmount = item.wInputIOURtnAmt ?? 0,
                                wPenalty = item.wInputPenaltyRtnAmt ?? 0,
                                wRefNo = item.wRefNo,
                                wRefRID = item.wIOURid,
                                wCurrCode = item.wCurrCode
                            });
                        }
                    }
                }

                if (OtherIOULst != null) {
                    if (OtherIOULst.Where(x => x.wInputIOURtnAmt > 0 || x.wInputPenaltyRtnAmt > 0).Any()) {
                        foreach (var item in OtherIOULst.Where(x => x.wInputIOURtnAmt > 0 || x.wInputPenaltyRtnAmt > 0)) {
                            _TransferXML.Add(new RollingCentreCheckOut_TransferModel {
                                wAgentCodeIn = wAgentCodeIn,
                                wType = "IOU",
                                wAmount = item.wInputIOURtnAmt ?? 0,
                                wPenalty = item.wInputPenaltyRtnAmt ?? 0,
                                wRefNo = item.wRefNo,
                                wRefRID = item.wIOURid,
                                wCurrCode = item.wCurrCode
                            });
                        }
                    }
                }
                #endregion



                char _TryRun = 'Y';
                SetRollingCentreCheckOutRt rt = new SetRollingCentreCheckOutRt() {
                    pRollingXML = _RollingXML.ToArray(),
                    pTransferXML = _TransferXML.ToArray(),
                    pTryRun = _TryRun
                };

                //SetRollingCentreCheckOutRp _rp = await _repository.SetRollingCentreCheckOutAsync(rt);

                CreatePopup(typeof(View.Popup.PopRollingCentreExchangeView), "PopRollingCentreExchange", new ModelBase() {
                    bRt = rt
                }, false);



            } finally {
                IsBusy = false;

            }
        }


        private async void GetAgentIOUList(string pAgentCodeIn, char? pRateType, string pCurrCode, string[] UsingIOURefNo) {

            try {

                GetRollingCentreAgentIOURt _rt = new GetRollingCentreAgentIOURt() {
                    pAgentCodeIn = pAgentCodeIn,
                    pRateType = pRateType.Value,
                    pCurrCode = pCurrCode

                };

                GetRollingCentreAgentIOURp _a = await _repository.GetRollingCentreAgentIOUAsync(_rt);
                if (_a.msg == "OK" && _a.wRecordCount > 0) {

                    //  IOULst_Using = _a.wLst.Where(o => UsingIOURefNo.Contains(o.wRefNo)).ToList();
                    //  OtherIOULst = _a.wLst.Except(IOULst_Using).ToList();

                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + ex.Message);
            }
        }


        private async void LoadICR(string pBatchGuid) {

            try {

                GetRollingCenterSourceHistoryICR_RollingCardRt _rt = new GetRollingCenterSourceHistoryICR_RollingCardRt() {
                    pBatchGuid = pBatchGuid,
                    pRefNo = "",
                    pSourceType = ""

                };

                GetRollingCenterSourceHistoryICR_RollingCardRp _a = await _repository.GetRollingCenterSourceHistoryICR_RollingCardAsync(_rt);
                if (_a.msg == "OK" && _a.wRecordCount > 0) {

                    GetRollingCenterLst_CHIPI = _a.wLst.Where(x => x.wCardCode == wAgentCardCodeDisplay && x.wICRStatus == 'O').ToList();
                    SetTableCheckOutAmt();
                }


            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }
        }


        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pRtnType == PopupResultType.Success)

                PopupClose(true);

            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }

        private string Convert_10K(decimal? pvalue) {
            return ((decimal)new Amount10kConvertor().Convert(pvalue ?? 0, null, null, null)).ToString(Share.Global.Constants.ConstantString.STR_AMT_FORMAT);
        }

        private void SetBalance() {
            wAvaliableAmt = (wTableCheckOutAmt - wChipCardAmt - wDrawCashAmt - wReturnMAmt - wPenaltyAmt) ?? 0;
        }

        private async void Load_IOUOutstandingByAgent(string pAgentCodeIn, int pCompNo, string pLocationGrp, string pCurrCode, string[] UsingIOURefNo) {
            try {
                // IsBusy4 = true;
                List<GetIOUOutstandingByAgentResult> _tempUsingLst = new List<GetIOUOutstandingByAgentResult>();

                GetIOUOutstandingByAgentRp _u = await _repository.GetIOUOutstandingByAgentAsync(new GetIOUOutstandingByAgentRt() {
                    pAgentCodeIn = pAgentCodeIn,
                    pCompNo = pCompNo,
                    pCurrCode = pCurrCode,
                    pLocationGrp = pLocationGrp,
                    pLineGrp = LoginInfo.wLineGrp,
                    pShowSubsidiary = 'N'
                });
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {

                        if (IOULst_Using != null) {
                            IOULst_Using.CollectionChanged -= Repayment_Full_Data_CollectionChanged;
                        }

                        ObservableCollection<GetIOUOutstandingByAgentResult> temp_IOULst_Using = new ObservableCollection<GetIOUOutstandingByAgentResult>();
                        temp_IOULst_Using.CollectionChanged += Repayment_Full_Data_CollectionChanged;

                        _tempUsingLst = _u.wLst.Where(o => UsingIOURefNo.Contains(o.wRefNo)).OrderByDescending(o => o.wCurDateTime).ToList();

                        foreach (GetIOUOutstandingByAgentResult item in new ObservableCollection<GetIOUOutstandingByAgentResult>(_tempUsingLst)) {

                            temp_IOULst_Using.Add(item);
                        }

                        IOULst_Using = temp_IOULst_Using;




                        if (OtherIOULst != null) {
                            OtherIOULst.CollectionChanged -= Repayment_Full_Data_CollectionChanged;
                        }

                        ObservableCollection<GetIOUOutstandingByAgentResult> temp_OtherIOULst = new ObservableCollection<GetIOUOutstandingByAgentResult>();

                        temp_OtherIOULst.CollectionChanged += Repayment_Full_Data_CollectionChanged;

                        foreach (GetIOUOutstandingByAgentResult item
                                    in new ObservableCollection<GetIOUOutstandingByAgentResult>
                                    (_u.wLst.Except(_tempUsingLst).OrderByDescending(o => o.wCurDateTime))) {

                            temp_OtherIOULst.Add(item);
                        }

                        OtherIOULst = temp_OtherIOULst;


                    }



                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                //IsBusy4 = false;
            }

        }

        private void Repayment_Full_Data_CollectionChanged(object sender, System.Collections.Specialized.NotifyCollectionChangedEventArgs e) {
            if (e.Action == System.Collections.Specialized.NotifyCollectionChangedAction.Remove) {
                foreach (GetIOUOutstandingByAgentResult item in e.OldItems) {
                    //Removed items
                    item.PropertyChanged -= Repayment_Full_Data_item_PropertyChanged;
                }
            } else if (e.Action == System.Collections.Specialized.NotifyCollectionChangedAction.Add) {
                foreach (GetIOUOutstandingByAgentResult item in e.NewItems) {
                    //Added items
                    item.PropertyChanged += Repayment_Full_Data_item_PropertyChanged;
                }
            }
        }

        private void Repayment_Full_Data_item_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {



            if (e.PropertyName == "wInputIOURtnAmt") {
                GetIOUOutstandingByAgentResult _data = (GetIOUOutstandingByAgentResult)sender;

                if (_data.wInputIOURtnAmt > _data.wOutstanding) {
                    _data.wInputIOURtnAmt = _data.wOutstanding;
                } else {

                    wReturnMAmt = (IOULst_Using.Select(x => x.wInputIOURtnAmt).Sum() ?? 0) + (OtherIOULst.Select(x => x.wInputIOURtnAmt).Sum() ?? 0);
                }




            }
            if (e.PropertyName == "wInputPenaltyRtnAmt") {

                GetIOUOutstandingByAgentResult _data = (GetIOUOutstandingByAgentResult)sender;

                if (_data.wInputPenaltyRtnAmt > _data.wPenaltyAmt) {
                    _data.wInputPenaltyRtnAmt = _data.wPenaltyAmt;
                } else {

                    wPenaltyAmt = (IOULst_Using.Select(x => x.wInputPenaltyRtnAmt).Sum() ?? 0) + (OtherIOULst.Select(x => x.wInputPenaltyRtnAmt).Sum() ?? 0);
                }


            }
        }


        private void SetTableCheckOutAmt() {
            wTableCheckOutAmt = 0;
            wTableCheckOutAmt = wCheckOutCashAmt + wCheckOutChipAmt + GetRollingCenterLst_CHIPI.Select(x => x.wICRAmount).Sum();
        }

        #endregion




    }

}