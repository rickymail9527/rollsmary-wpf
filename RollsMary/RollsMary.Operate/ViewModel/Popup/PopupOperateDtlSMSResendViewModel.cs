using GalaSoft.MvvmLight.Command;
using RollsMary.Operate.OperateDbService;
using RollsMary.Operate.Service;
using RollsMary.Operate.View.Popup;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Operate.ViewModel.Popup {
    /// <summary>
    /// SMS重發
    /// </summary>
    public class PopupOperateDtlSMSResendViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupOperateDtlSMSResendViewModel>(TypeKey);
        }

        private OperateDbRepository __repositoryDb;

        public PopupOperateDtlSMSResendViewModel() {
            __repositoryDb = new OperateDbRepository();
            // OpSMSCommand = new RelayCommand(OnOpSMSCommand);

        }


        #region properties


        private string _TxtRefNo;

        public string TxtRefNo {
            get { return _TxtRefNo; }
            set {
                Set(() => TxtRefNo, ref _TxtRefNo, value);
            }
        }

        private int _TxtSeqNo;
        public int TxtSeqNo {
            get { return _TxtSeqNo; }
            set {
                Set(() => TxtSeqNo, ref _TxtSeqNo, value);
            }
        }


        private bool _IsEnabledConfirm;
        public bool IsEnabledConfirm {
            get {
                return _IsEnabledConfirm;
            }
            set {
                Set(() => IsEnabledConfirm, ref _IsEnabledConfirm, value);
            }
        }

        private bool _IsEnabledOpSMSPreview;
        public bool IsEnabledOpSMSPreview {
            get {
                return _IsEnabledOpSMSPreview;
            }
            set {
                Set(() => IsEnabledOpSMSPreview, ref _IsEnabledOpSMSPreview, value);
            }
        }

        //private int _TxtSectionNo;
        //public int TxtSectionNo {
        //    get { return _TxtSectionNo; }
        //    set {
        //        Set(() => TxtSectionNo, ref _TxtSectionNo, value);
        //    }
        //}

        private ObservableCollection<Option> _smsTypeList;

        public ObservableCollection<Option> SmsTypeList {
            get { return _smsTypeList; }
            set { Set(() => SmsTypeList, ref _smsTypeList, value); }
        }


        private Option _SelectedItem;
        public Option SelectedItem {
            get { return _SelectedItem; }
            set {
                Set(() => SelectedItem, ref _SelectedItem, value);
            }
        }

        private GetOperateTranDtlResult _OperateTranDtl;
        public GetOperateTranDtlResult OperateTranDtl {
            get {
                if (_OperateTranDtl == null)
                    _OperateTranDtl = new GetOperateTranDtlResult();
                return _OperateTranDtl;
            }
            set {
                Set(() => OperateTranDtl, ref _OperateTranDtl, value);
                if (OperateTranDtl != null) {
                    OperateTranDtl.PropertyChanged -= OperateTranDtl_PropertyChanged;
                    OperateTranDtl.PropertyChanged += OperateTranDtl_PropertyChanged;
                }
            }
        }

        private List<GetOperateTranDtlCapitalResult> _OperateTranDtlCapitalLst;
        public List<GetOperateTranDtlCapitalResult> OperateTranDtlCapitalLst {
            get {
                if (_OperateTranDtlCapitalLst == null)
                    _OperateTranDtlCapitalLst = new List<GetOperateTranDtlCapitalResult>();
                return _OperateTranDtlCapitalLst;
            }
            set {
                Set(() => OperateTranDtlCapitalLst, ref _OperateTranDtlCapitalLst, value);
            }
        }
        private int __LastSectionNo;
        #endregion

        #region Command
        //public RelayCommand OpSMSCommand { get; set; }
        private ICommand _OpSMSCommand;
        public ICommand OpSMSCommand {
            get {
                if (_OpSMSCommand == null) {
                    _OpSMSCommand = new RelayCommand(OnOpSMSCommand);
                }
                return _OpSMSCommand;
            }
        }

        private ICommand _OpSMSPreviewCommand;
        public ICommand OpSMSPreviewCommand {
            get {
                if (_OpSMSPreviewCommand == null) {
                    _OpSMSPreviewCommand = new RelayCommand(OnOpSMSPreviewCommand);
                }
                return _OpSMSPreviewCommand;
            }
        }
        #endregion

        #region public function
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.POPUPOPDTLSMSRESEND;
            ModuleTitle = Lang.typePOPUPOPDTLSMSRESEND_Core;
            this.TitleName = Lang.typePOPUPOPDTLSMSRESEND_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            if (ParamIn != null && ParamIn.bData is GetOperateTranDtlResult) {
                GetOperateTranDtlResult _operateTranDtl = (GetOperateTranDtlResult)ParamIn.bData;
                if (_operateTranDtl != null) {
                    OperateTranDtl = new GetOperateTranDtlResult() {
                        RowID = _operateTranDtl.RowID,
                        wRefNo = _operateTranDtl.wRefNo,
                        wSeqNo = _operateTranDtl.wSeqNo,
                        wSectionNo = _operateTranDtl.wSectionNo,
                        wAgentCodeIn = _operateTranDtl.wAgentCodeIn

                    };

                    TxtRefNo = OperateTranDtl.wRefNo;
                    TxtSeqNo = OperateTranDtl.wSeqNo;
                }
                LoadOperateTranDtlCapitalList();
            }

            base.Preload();
        }
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pActionType == "SMS_RESEND") {
                SMSOperation(false);
            }
        }

        #endregion

        #region private function
        private void OnOpSMSCommand() {
            if (!OperateTranDtlCapitalLst.Where(r => r.wRefNo == TxtRefNo.ToUpper() && r.wSeqNo == TxtSeqNo && r.wSectionNo == OperateTranDtl.wSectionNo).Any()) {
                ShowMessage(DialogType.Caution, Lang.txtGameSeq + Lang.global_msgInfoNotFound);
                return;
            }

            if (SmsTypeList.Count <= 0 || SelectedItem == null || string.IsNullOrEmpty(SelectedItem.Key)) {
                ShowMessage(DialogType.Caution, Lang.global_msgInfoInputMissing);
                return;
            }

            Check_ActionCodeProcess("SMS_RESEND", new ModelBase() {
                bActionType = ActionType.EDIT
            });
        }

        private void OnOpSMSPreviewCommand() {
            if (!OperateTranDtlCapitalLst.Where(r => r.wRefNo == TxtRefNo.ToUpper() && r.wSeqNo == TxtSeqNo && r.wSectionNo == OperateTranDtl.wSectionNo).Any()) {
                ShowMessage(DialogType.Caution, Lang.txtGameSeq + Lang.global_msgInfoNotFound);
                return;
            }

            if (SmsTypeList.Count <= 0 || SelectedItem == null || string.IsNullOrEmpty(SelectedItem.Key)) {
                ShowMessage(DialogType.Caution, Lang.global_msgInfoInputMissing);
                return;
            }

            List<Share.Models.SMS.SetSMSModel> _setSMSModel = SMSOperation(true);
            if (_setSMSModel != null) {
                CreatePopup(typeof(PopupOperateSMSPreviewView), "OPERATESMSPREVIEW_POPUP", new ModelBase() { bData = _setSMSModel, bFunctionCd = "OPERATESMSPREVIEW_POPUP" }, true, ActionType.INSERT);
            }

        }


        private List<Share.Models.SMS.SetSMSModel> SMSOperation(bool isPreview) {
            // 1 設定中, 2 要求開場, 
            // 3 要求修改, 4 要求取消, 5 要求加彩, 6 要求離場
            // 9 已取消, 10 已離場, 11 己結算
            string _smsType = "";
            GetOperateTranDtlResult _operateTranDtl = (GetOperateTranDtlResult)ParamIn.bData;
            int _seqNo = _operateTranDtl.wSeqNo;
            int _sectionNo = OperateTranDtl.wSectionNo ?? 0;
            long _operateTranDtlRID = OperateTranDtl.RowID;
            bool _isUpdateRatio = false;
            IsBusy = true;
            IsEnabledConfirm = false;
            IsEnabledOpSMSPreview = false;
            //1.佔成改變TEMPLATE 是跟原來的...跟開場SMS 一樣的但在最頂加一條叫[更正]
            //2.只有佔成有改變的營運公司才需要收...不變的公司...不用收...來貨人 & SMS的管理層也需要收
            //3.開場之後修改佔成才發SMS(admin mode修改是不發的)，其實這裡只有續場的修改佔成的時候才會發
            List<long> _operateCompChgIDLst = null;
            List<long> _operateDelCompRIDLst = null;
            List<Share.Models.SMS.SetSMSModel> _smsModelList = new List<Share.Models.SMS.SetSMSModel>();

            switch (SelectedItem.Key) {
                case "2":
                    if (_seqNo == 1 || OperateTranDtl.wSectionNo > 1) {
                        _smsType = SMSTemplateType.SMS_OPERATE_RM_OPEN;

                    } else {
                        _smsType = SMSTemplateType.SMS_OPERATE_RM_OPENCONT;
                    }
                    if (OperateTranDtl.wSectionNo > 1) {
                        _isUpdateRatio = true;
                    }
                    break;
                case "5":
                    _smsType = SMSTemplateType.SMS_OPERATE_RM_ADDCAPITAL;
                    if (OperateTranDtlCapitalLst.Where(r => r.wSectionNo == OperateTranDtl.wSectionNo && r.wType.Contains("ADDCAPITAL")).OrderByDescending(o => o.wStep).Select(s => s.wType).FirstOrDefault() == "OPEN_ADDCAPITAL") {
                        _isUpdateRatio = true;
                    }
                    break;

                case "10":
                    if (_seqNo == 1 || OperateTranDtl.wSectionNo < __LastSectionNo) {
                        _smsType = SMSTemplateType.SMS_OPERATE_RM_CLOSE;
                    } else {
                        _smsType = SMSTemplateType.SMS_OPERATE_RM_CLOSECONT;
                    }
                    if (OperateTranDtl.wSectionNo < __LastSectionNo) {
                        _isUpdateRatio = true;
                    }
                    break;
                case "11":
                    _smsType = SMSTemplateType.SMS_OPERATE_RM_SETTLE_CU;
                    _operateTranDtlRID = OperateTranDtlCapitalLst.Select(s => s.wLastOperateTranDtlRID).FirstOrDefault() ?? 0;
                    _sectionNo = OperateTranDtlCapitalLst.Select(s => s.wLastSectionNoOfLastSeq).FirstOrDefault() ?? 0;
                    break;

            }
            //暫時不需要發佔成公司
            //if (_isUpdateRatio) {
            //    GetOperateTranComp_ResendRt _rt = new GetOperateTranComp_ResendRt() {
            //        pRefNo = OperateTranDtlCapitalLst.Select(s => s.wRefNo).FirstOrDefault(),
            //        pSeqNo = _seqNo,
            //        pSectionNo = _sectionNo
            //    };
            //    GetOperateTranComp_ResendRp _rp = __repositoryDb.GetOperateTranComp_Resend(_rt);
            //    if (_rp.msg == "OK" && _rp.wRecordCount > 0) {
            //        List<GetOperateTranComp_ResendResult> _lst = _rp.wLst.ToList();
            //        _operateCompChgIDLst = _lst.Select(s => s.wOperateCompRID ?? 0).ToList();
            //    }
            //}

            try {

                if (!string.IsNullOrEmpty(_smsType)) {
                    Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                    _smsModel.wAgentCodeIn = OperateTranDtl.wAgentCodeIn;
                    _smsModel.SMSType = _smsType;
                    _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                    _smsModel.ActionType = 'I';
                    _smsModel.RowID = _operateTranDtlRID;
                    _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
                    _smsModel.pSectionNo = _sectionNo;
                    _smsModel.pIsUpdateRatio = _isUpdateRatio;
                    _smsModelList.Add(_smsModel);
                }

                //if (_smsModelList != null && _smsModelList.Count > 0) {
                //    if (isPreview) {
                //        _sMSResultModel = SMSPreviewOperateDb(_smsModelList, false, _operateCompChgIDLst, _operateDelCompRIDLst, true, true);
                //    } else {
                //        SendSMSOperateDb(_smsModelList, false, _operateCompChgIDLst, _operateDelCompRIDLst, true);
                //    }

                //}
                return _smsModelList;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + ex.Message);
                return null;
            } finally {
                IsBusy = false;
                IsEnabledConfirm = true;
                IsEnabledOpSMSPreview = true;
            }
        }


        private async void LoadOperateTranDtlCapitalList() {
            GetOperateTranDtlCapitalRt _rt = new GetOperateTranDtlCapitalRt() { pOperateTranDtlRID = OperateTranDtl.RowID };
            GetOperateTranDtlCapitalRp _rp = await __repositoryDb.GetOperateTranDtlCapitalAsync(_rt);

            if (_rp.msg == "OK") {
                if (_rp.wRecordCount > 0) {
                    OperateTranDtlCapitalLst = _rp.wLst.ToList();
                    __LastSectionNo = OperateTranDtlCapitalLst.Select(s => s.wLastSectionNo).FirstOrDefault() ?? 0;
                    LoadSmsTypeList();
                } else {
                    ShowMessage(DialogType.Caution, Lang.txtGameSeq + Lang.global_msgInfoNotFound);
                }

            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }

        }

        private void LoadSmsTypeList() {
            int _index = 0;
            SmsTypeList = new ObservableCollection<Option>();
            //開場
            SmsTypeList.Insert(_index, new Option() { Key = "2", Title = Lang.SMS_OPERATE_OPEN });
            _index++;

            //加彩
            if (OperateTranDtlCapitalLst.Where(r => r.wSectionNo == OperateTranDtl.wSectionNo && r.wType.Contains("ADDCAPITAL")).Any()) {
                SmsTypeList.Insert(_index, new Option() { Key = "5", Title = Lang.SMS_OPERATE_ADDCAPITAL });
                _index++;
            }

            //離場(場內離場).1.當TxtSectionNo < LastSectionStatusPlace 時 , 2. 當TxtSectionNo = wLastSectionNo 時,wLastSectionStatusOperate = 10 && wLastSectionStatusPlace = 2
            if (OperateTranDtl.wSectionNo < __LastSectionNo || OperateTranDtlCapitalLst.Where(r => (r.wLastSectionStatusOperate == "10" && r.wLastSectionStatusPlace == "2" || r.wLastSectionStatusOperate == "11") && r.wLastSectionNo == OperateTranDtl.wSectionNo).Any()) {
                SmsTypeList.Insert(_index, new Option() { Key = "10", Title = Lang.SMS_OPERATE_CLOSE });
                _index++;
            }
            //結算
            if (OperateTranDtlCapitalLst.Where(r => r.wLastSeqStatusOperate == "11" && r.wLastSeqStatusPlace == "2").Any()) {
                SmsTypeList.Insert(_index, new Option() { Key = "11", Title = Lang.SMS_OPERATE_SETTLE_CU });
            }

            //  SelectedItem = SmsTypeList.FirstOrDefault();

            if (SmsTypeList.Count > 0) {
                IsEnabledConfirm = true;
                IsEnabledOpSMSPreview = true;
            } else {
                IsEnabledConfirm = false;
                IsEnabledOpSMSPreview = false;
            }
        }

        private void OperateTranDtl_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wSectionNo":
                    IsEnabledConfirm = false;
                    IsEnabledOpSMSPreview = false;
                    int _txtSectionNo = OperateTranDtl.wSectionNo ?? 0;
                    if (_txtSectionNo <= 0 || _txtSectionNo > __LastSectionNo) {
                        SmsTypeList = new ObservableCollection<Option>();
                        ShowMessage(DialogType.Information, Lang.txtGameSeq + Lang.global_msgInfoNotFound);
                    } else {
                        LoadSmsTypeList();
                    }
                    break;
            }

        }

        #endregion



    }
}
