using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Operate.OperateDbService;
using RollsMary.Operate.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Operate.ViewModel {
    /// <summary>
    /// SMS重發  
    /// </summary>
    public class OperateSMSResendViewModel : ViewModelBase {

        public override void Cleanup() {
            if (_spvm != null) {
                _spvm.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<OperateSMSResendViewModel>(TypeKey);
        }

        #region properties
        private OperateDbRepository __repositoryDb;
        private string __actionDesc;
        #endregion

        #region Constructor
        public OperateSMSResendViewModel() {
            __repositoryDb = new OperateDbRepository();
            // ResendSMSCommand = new RelayCommand(OnResendSMS);

        }
        #endregion

        #region getter and setter
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<SearchPanelModel>();

                    //單號
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.Text1,
                        pVisibility = true,
                        pSeq = 1,
                        pText_Text = Lang.wRefNo,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                    //場次
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.Text2,
                        pVisibility = true,
                        pSeq = 2,
                        pText_Text = Lang.txtGame,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                    //局號
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.Text3,
                        pVisibility = true,
                        pSeq = 3,
                        pText_Text = Lang.txtGameSeq,
                        pParentPanel = ParentPanel.NormalPanel
                    });


                    //SMS類型
                    // List<Option> options1 = SMSResendTypeLst.Options;
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.UcList1,
                        pVisibility = true,
                        pSeq = 4,
                        pUcList_ItemList = new List<Option>(),
                        pUcList_ItemListName = Lang.txtSMSType,
                        // pUcList_ShowType = UcListShowType.ComboBox,
                        pParentPanel = ParentPanel.NormalPanel
                    });

                    InitSearchPanel();
                }
                if (_spvm != null) {
                    _spvm.PropertyChanged -= SearchPanelVM_PropertyChanged;
                    _spvm.PropertyChanged += SearchPanelVM_PropertyChanged;
                }
                return _spvm;

            }


        }

        private bool _IsEnableSMSRESEND = false;

        public bool IsEnableSMSRESEND {
            get { return _IsEnableSMSRESEND; }
            set { Set(() => IsEnableSMSRESEND, ref _IsEnableSMSRESEND, value); }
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

        private int __wLastSectionNoOfLastSeq;

        #endregion

        #region ICommand
        //public ICommand ResendSMSCommand { get; set; }
        private ICommand _ResendSMSCommand;
        public ICommand ResendSMSCommand {
            get {
                if (_ResendSMSCommand == null) {
                    _ResendSMSCommand = new RelayCommand(OnResendSMS);
                }
                return _ResendSMSCommand;
            }
        }
        #endregion

        #region public functions

        public override void Preload() {
            // InitControl();
            InitPage();
            //  Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.OPERATESMSRESEND;
            ModuleTitle = "SMSResend";
            this.TitleName = Lang.typeOPERATESMSRESEND_Core;
            base.Set_ViewModel();
        }


        public override void Run_ResetCommand() {
            InitSearchPanel();
            base.Run_ResetCommand();
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pActionType == "SMS_RESEND") {
                SendSMS();
            }

        }


        #endregion

        #region private functions

        //private void InitControl() {
        //    _spvm.RefreshLayout();
        //}


        private void InitPage() {

            //base.TitleName = Lang.typeOPERATESMSRESEND_Core;
            //TitleName = Lang.typeOPERATESMSRESEND_Core;
            //FunctionCd = ViewModelCode.OPERATESMSRESEND;
            //_spvm.UcList1VM.ItemList = SMSResendTypeLst.Options;

            //重置搜索類型
            // _spvm.UcList1VM.SelectedItem = null;
            IsEnableSMSRESEND = Check_RoleFunction("SMS_RESEND", FunctionCd);
            base.Set_ViewModel();
        }

        private void InitSearchPanel() {
            _spvm.wText1 = string.Empty;
            _spvm.wText2 = string.Empty;
            _spvm.wText3 = string.Empty;
            _spvm.UcList1VM.ItemList = new List<Option>();
            _spvm.UcList1VM.SelectedItem = null;
        }

        //private async void SaveLog(bool flag = false) {
        //    WriteUserEnquiryLogRt _rt = new WriteUserEnquiryLogRt();
        //    if (!flag) {
        //        string _selAgentCodeIn;
        //        // save log              
        //        __actionDesc = "";
        //        __actionDesc += " " + Lang.global_txtComp + ":" + _spvm.UcCompanyVM.SelectedCompany.wCName;
        //        _selAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn ?? "";
        //        if (_spvm.UcList1VM.SelectedItem != null) {
        //            __actionDesc += " +" + Lang.global_txtSearchType + ":" + _spvm.UcList1VM.SelectedItem.Title;
        //        }
        //        if (_spvm.UcDateTimePeriodVM.wFmDate != null) {
        //            __actionDesc += " +" + Lang.txtDateRange + ":" + ((DateTime)_spvm.UcDateTimePeriodVM.wFmDate).ToString(ConstantString.STR_DATETIME);
        //        }
        //        if (_spvm.UcDateTimePeriodVM.wToDate != null) {
        //            __actionDesc += Lang.txtDateTo + " " + ((DateTime)_spvm.UcDateTimePeriodVM.wToDate).ToString(ConstantString.STR_DATETIME);
        //        }

        //        if (_spvm.UcList2VM.SelectedItem != null) {
        //            __actionDesc += " +" + Lang.wStatus + ":" + _spvm.UcList2VM.SelectedItem.Title;
        //        }
        //        _rt.pAgentCodeIn = _selAgentCodeIn;
        //        __actionDesc = __actionDesc == "" ? "" : Lang.txtButton + ":" + Lang.global_btnSearch + " " + Lang.txtOption + __actionDesc;
        //    } else {
        //        __actionDesc = "";
        //        if (wSmsNo.Trim() != "")
        //            __actionDesc += ((__actionDesc == "") ? "" : " +") + Lang.txtExtraNumber + ":" + wSmsNo.Trim();

        //        if (wSeqNo != 0)
        //            __actionDesc += ((__actionDesc == "") ? "" : " +") + Lang.txtNumber + ":" + Convert.ToString(wSeqNo);
        //        if (_spvm.UcCompanyVM.SelectedCompany != null) {
        //            if (_spvm.UcCompanyVM.SelectedCompany.wRoomId != null)
        //                __actionDesc += ((__actionDesc == "") ? "" : " +") + Lang.wLocation + ":" + _spvm.UcCompanyVM.SelectedCompany.wCName;
        //        }
        //        __actionDesc += ((__actionDesc == "") ? "" : " +") + Lang.wMontly + ":" + Convert.ToString(wYear) + Lang.wYear + Convert.ToString(wMonth) + Lang.wMonth;

        //        __actionDesc = __actionDesc == "" ? "" : Lang.txtButton + ":" + Lang.btnSearchSMSSeqNo + " " + Lang.txtOption + __actionDesc;
        //    }
        //    _rt.pRecordType = "AGENT";
        //    _rt.pComputerName = LoginInfo.wMachineName;
        //    _rt.pMacAddress = "";
        //    _rt.pAgentCodeIn = _rt.pAgentCodeIn ?? "";
        //    _rt.pPage = FunctionCd;
        //    _rt.pPageName = Lang.ResourceManager.GetString("type" + FunctionCd + "_Core");
        //    _rt.pAction = "Read";
        //    _rt.pImgType = "";
        //    _rt.pCompNo = LoginInfo.wCompNo;
        //    _rt.pUserRID = base.UpdateUserRid ?? 0;
        //    _rt.pActionDesc = __actionDesc;
        //    string _u = await __repository.WriteUserEnquiryLog(_rt);
        //    if (_u != "OK") {
        //        ShowMessage(DialogType.Information, Lang.global_MsgErrForWriteUserEnquiryLog + "\n" + _u);
        //    }
        //}

        private void OnResendSMS() {
            if (string.IsNullOrEmpty(_spvm.wText1) || string.IsNullOrEmpty(_spvm.wText2) || string.IsNullOrEmpty(_spvm.wText3) || _spvm.UcList1VM.ItemList.Count <= 0) {
                ShowMessage(DialogType.Caution, Lang.global_msgInfoInputMissing);
                return;
            }
            if (!InputValidation()) {
                return;
            }
            if (!OperateTranDtlCapitalLst.Where(r => r.wRefNo == _spvm.wText1.ToUpper() && r.wSeqNo == Convert.ToInt32(_spvm.wText2) && r.wSectionNo == Convert.ToInt32(_spvm.wText3)).Any()) {
                ShowMessage(DialogType.Caution, Lang.wReceiptNo + Lang.global_msgInfoNotFound);
                return;
            }

            Check_ActionCodeProcess("SMS_RESEND", new ModelBase() {
                bActionType = ActionType.EDIT
            });
            // SendSMS();
        }

        private void SendSMS() {
            // 1 設定中, 2 要求開場, 
            // 3 要求修改, 4 要求取消, 5 要求加彩, 6 要求離場
            // 9 已取消, 10 已離場, 11 己結算
            string _smsType = "";
            int _seqNo = Convert.ToInt32(_spvm.wText2);
            int _sectionNo = Convert.ToInt32(_spvm.wText3);
            int? _wLastSectionNo = OperateTranDtlCapitalLst.Where(r => r.wSeqNo == _seqNo).Select(s => s.wLastSectionNo).FirstOrDefault();
            string _agentCodeIn = OperateTranDtlCapitalLst.Where(r => r.wSeqNo == _seqNo && r.wSectionNo == _sectionNo).Select(s => s.wAgentCodeIn).FirstOrDefault();
            long _operateTranDtlRID = OperateTranDtlCapitalLst.Where(r => r.wSeqNo == _seqNo && r.wSectionNo == _sectionNo).Select(s => s.wOperateTranDtlRID).FirstOrDefault();
            bool _isUpdateRatio = false;
            IsBusy = true;
            //1.佔成改變TEMPLATE 是跟原來的...跟開場SMS 一樣的但在最頂加一條叫[更正]
            //2.只有佔成有改變的營運公司才需要收...不變的公司...不用收...來貨人 & SMS的管理層也需要收
            //3.開場之後修改佔成才發SMS(admin mode修改是不發的)，其實這裡只有續場的修改佔成的時候才會發
            List<long> _operateCompChgIDLst = null;
            List<long> _operateDelCompRIDLst = null;


            switch (_spvm.UcList1VM.SelectedItem.Key) {
                case "2":
                    if (_seqNo == 1 || _sectionNo > 1) {
                        _smsType = SMSTemplateType.SMS_OPERATE_RM_OPEN;

                    } else {
                        _smsType = SMSTemplateType.SMS_OPERATE_RM_OPENCONT;
                    }
                    if (_sectionNo > 1) {
                        _isUpdateRatio = true;
                    }
                    break;
                case "5":
                    _smsType = SMSTemplateType.SMS_OPERATE_RM_ADDCAPITAL;
                    if (OperateTranDtlCapitalLst.Where(r => r.wSectionNo == _sectionNo && r.wType.Contains("ADDCAPITAL")).OrderByDescending(o => o.wStep).Select(s => s.wType).FirstOrDefault() == "OPEN_ADDCAPITAL") {
                        _isUpdateRatio = true;
                    }
                    break;

                case "10":
                    if (_seqNo == 1 || _sectionNo < _wLastSectionNo) {
                        _smsType = SMSTemplateType.SMS_OPERATE_RM_CLOSE;
                    } else {
                        _smsType = SMSTemplateType.SMS_OPERATE_RM_CLOSECONT;
                    }
                    if (_sectionNo < _wLastSectionNo) {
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
                List<Share.Models.SMS.SetSMSModel> _smsModelList = new List<Share.Models.SMS.SetSMSModel>();

                if (_smsType != null) {
                    Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                    _smsModel.wAgentCodeIn = _agentCodeIn;
                    _smsModel.SMSType = _smsType;
                    _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                    _smsModel.ActionType = 'I';
                    _smsModel.RowID = _operateTranDtlRID;
                    _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
                    _smsModel.pSectionNo = _sectionNo;
                    _smsModel.pIsUpdateRatio = _isUpdateRatio;
                    _smsModelList.Add(_smsModel);
                }

                if (_smsModelList != null && _smsModelList.Count > 0) {
                    SendSMSOperateDb(_smsModelList, false, _operateCompChgIDLst, _operateDelCompRIDLst, true);
                }
            } finally {
                IsBusy = false;
            }
        }

        private void SearchPanelVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {

                case "wText1":
                case "wText2":
                case "wText3":

                    if (!string.IsNullOrEmpty(_spvm.wText1) && !string.IsNullOrEmpty(_spvm.wText2) && !string.IsNullOrEmpty(_spvm.wText3)) {
                        if (InputValidation()) {
                            LoadOperateTranDtlCapitalList();
                        }
                    }

                    break;
                default:
                    break;
            }
        }

        private async void LoadOperateTranDtlCapitalList() {
            GetOperateTranDtlCapitalRt _rt = new GetOperateTranDtlCapitalRt() { pRefNo = _spvm.wText1 };
            GetOperateTranDtlCapitalRp _rp = await __repositoryDb.GetOperateTranDtlCapitalAsync(_rt);
            _spvm.UcList1VM.ItemList = new List<Option>();
            if (_rp.msg == "OK") {
                if (_rp.wRecordCount > 0) {
                    OperateTranDtlCapitalLst = _rp.wLst.ToList();
                    __wLastSectionNoOfLastSeq = OperateTranDtlCapitalLst.Select(s => s.wLastSectionNoOfLastSeq).FirstOrDefault() ?? 0;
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
            int _txtSeqNo = Convert.ToInt32(_spvm.wText2);
            int _txtSectionNo = Convert.ToInt32(_spvm.wText3);
            int? _wLastSectionNo = OperateTranDtlCapitalLst.Where(r => r.wSeqNo == _txtSeqNo).Select(s => s.wLastSectionNo).FirstOrDefault();
            int? _wLastSeqNo = OperateTranDtlCapitalLst.Select(s => s.wLastSeqNo).FirstOrDefault();
            _spvm.UcList1VM.ItemList = new List<Option>();

            OperateTranDtlCapitalLst = OperateTranDtlCapitalLst.Where(r => r.wSeqNo == _txtSeqNo).ToList();

            if (!OperateTranDtlCapitalLst.Where(r => r.wSeqNo == _txtSeqNo && r.wSectionNo == _txtSectionNo).Any()) {
                ShowMessage(DialogType.Caution, Lang.txtGameSeq + Lang.global_msgInfoNotFound);
                return;
            }

            List<Option> SmsTypeList = new List<Option>();
            //開場
            if (OperateTranDtlCapitalLst.Where(r => r.wSeqNo == _txtSeqNo && r.wSectionNo == _txtSectionNo).Any()) {
                SmsTypeList.Insert(_index, new Option() { Key = "2", Title = Lang.SMS_OPERATE_OPEN });
                _index++;
            }

            //if (_sectionNo == 1 && _seqNo <= OperateTranDtlCapitalLst.Select(s => s.wLastSeqNo).FirstOrDefault()) {
            //    SmsTypeList.Insert(_index, new Option() { Key = "2", Title = Lang.SMS_OPERATE_OPEN });
            //    _index++;
            //}

            //加彩
            if (OperateTranDtlCapitalLst.Where(r => r.wSeqNo == _txtSeqNo && r.wSectionNo == _txtSectionNo && r.wType.Contains("ADDCAPITAL")).Any()) {
                SmsTypeList.Insert(_index, new Option() { Key = "5", Title = Lang.SMS_OPERATE_ADDCAPITAL });
                _index++;
            }

            //離場(場內離場).1.當TxtSectionNo < LastSectionStatusPlace 時 , 2. 當TxtSectionNo = wLastSectionNo 時,wLastSectionStatusOperate = 10 && wLastSectionStatusPlace = 2
            if (_txtSeqNo < _wLastSeqNo || (_txtSeqNo == _wLastSeqNo && _txtSectionNo < __wLastSectionNoOfLastSeq) || (_txtSeqNo == _wLastSeqNo && _txtSectionNo == __wLastSectionNoOfLastSeq && OperateTranDtlCapitalLst.Where(r => (r.wLastSectionStatusOperate == "10" && r.wLastSectionStatusPlace == "2" || r.wLastSectionStatusOperate == "11")).Any())) {
                SmsTypeList.Insert(_index, new Option() { Key = "10", Title = Lang.SMS_OPERATE_CLOSE });
                _index++;
            }

            //if (_sectionNo < _lastSectionNo || OperateTranDtlCapitalLst.Where(r => (r.wLastSectionStatusOperate == "10" && r.wLastSectionStatusPlace == "2" || r.wLastSectionStatusOperate == "11") && r.wLastSectionNo == _sectionNo).Any()) {
            //    SmsTypeList.Insert(_index, new Option() { Key = "10", Title = Lang.SMS_OPERATE_CLOSE });
            //    _index++;
            //}
            //結算
            if (OperateTranDtlCapitalLst.Where(r => r.wSeqNo == _txtSeqNo && r.wSectionNo == _txtSectionNo && r.wLastSeqStatusOperate == "11" && r.wLastSeqStatusPlace == "2").Any()) {
                SmsTypeList.Insert(_index, new Option() { Key = "11", Title = Lang.SMS_OPERATE_SETTLE_CU });
            }

            //SelectedItem = SmsTypeList.FirstOrDefault();
            _spvm.UcList1VM.ItemList = SmsTypeList;


        }

        private bool InputValidation() {

            int _seqNo = 0;
            int _sectionNo = 0;
            bool _bTest2 = int.TryParse(_spvm.wText2, out _seqNo);
            bool _bTest3 = int.TryParse(_spvm.wText3, out _sectionNo);
            bool _bValidate = true;

            if (!_bTest2) {
                _spvm.wText2 = null;
                _bValidate = false;
                ShowMessage(DialogType.Caution, Lang.global_txtInput + Lang.txtExtName + Lang.global_txtInvalid);

            }
            if (!_bTest3) {
                _spvm.wText3 = null;
                _bValidate = false;
                ShowMessage(DialogType.Caution, Lang.global_txtInput + Lang.txtExtName + Lang.global_txtInvalid);

            }
            if (_seqNo <= 0) {
                _spvm.wText2 = null;
                _bValidate = false;
                ShowMessage(DialogType.Caution, Lang.txtGameSeq + Lang.global_msgInfoNotFound);
            }
            if (_sectionNo <= 0) {
                _spvm.wText3 = null;
                _bValidate = false;
                ShowMessage(DialogType.Caution, Lang.txtGameSeq + Lang.global_msgInfoNotFound);
            }

            return _bValidate;
        }



        #endregion
    }
}
