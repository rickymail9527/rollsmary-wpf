using AcsFabric.Data.Helper;
using GalaSoft.MvvmLight.Command;
using RollsMary.Operate.OperateDbService;
using RollsMary.Operate.Service;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Models.SMS;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;


namespace RollsMary.Operate.ViewModel.Popup {
    /// <summary>
    /// 發送短信預覽
    /// </summary>
    public class PopupOpSmsDemoViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupOpSmsDemoViewModel>(TypeKey);
        }

        private OperateDbRepository __repositoryDb;

        public PopupOpSmsDemoViewModel() {
            __repositoryDb = new OperateDbRepository();
            OpSMSCommand = new RelayCommand(OnOpSMSCommand);
            LoadSmsTypeList();
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.POPUPOPSMSDEMO;
            ModuleTitle = Lang.txtPopupSMSPreview;
            TitleName = Lang.txtPopupSMSPreview;

            base.Set_ViewModel();
        }

        #region properties
        private string _OpSmsType;

        public string OpSmsType {
            get { return _OpSmsType; }
            set {
                Set(() => OpSmsType, ref _OpSmsType, value);
            }
        }

        private bool __IsUpdateRatio = false;
        public bool IsUpdateRatio {
            get { return __IsUpdateRatio; }
            set {
                Set(() => IsUpdateRatio, ref __IsUpdateRatio, value);
            }
        }


        private ObservableCollection<Option> __smsTypeList;

        public ObservableCollection<Option> SmsTypeList {
            get { return __smsTypeList; }
            set { Set(() => SmsTypeList, ref __smsTypeList, value); }
        }



        private string _StatusOperate = "2";

        public string StatusOperate {
            get { return _StatusOperate; }
            set { Set(() => StatusOperate, ref _StatusOperate, value); }
        }

        private long _OperateTranDtlRID = 110582;

        public long OperateTranDtlRID {
            get { return _OperateTranDtlRID; }
            set { Set(() => OperateTranDtlRID, ref _OperateTranDtlRID, value); }
        }

        private int _sectionNo = 1;

        public int SectionNo {
            get { return _sectionNo; }
            set { Set(() => SectionNo, ref _sectionNo, value); }
        }
        #endregion


        #region Command
        public RelayCommand OpSMSCommand { get; set; }
        #endregion

        #region function
        private void OnOpSMSCommand() {
            //GetOperateTranDtlResult SendSMS(SMSTemplateType.SMS_OPERATE_OPEN);
            List<GetOperateTranDtlResult> _lst = new List<GetOperateTranDtlResult>();
            _lst.Add(new GetOperateTranDtlResult() { RowID = OperateTranDtlRID });

            SendSMS(_lst, _StatusOperate);
        }

        private async void SendSMS(string _smsType) {
            // Foreign Status 
            // 1 設定中, 2 要求開場, 
            // 3 要求修改, 4 要求取消, 5 要求加彩, 6 要求離場
            // 9 已取消, 10 已離場, 11 己結算


            if (!string.IsNullOrEmpty(_smsType)) {
                List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();

                // foreach (SetForeignResult _tmp in pResult) {
                GetSMSOperateCustStatusRp _rp = await __repositoryDb.GetSMSOperateCustStatus(new GetSMSOperateCustStatusRt() { RowID = 1 });
                SMSOperateCustStatusModel _result = _rp.wLst.FirstOrDefault().CastWithPropertyNames<SMSOperateCustStatusModel>();
                List<SMSOperateCustStatusModel> _resultList = new List<SMSOperateCustStatusModel>();
                _resultList.Add(_result);
                Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                _smsModel.wAgentCodeIn = "1000048649";
                _smsModel.SMSType = _smsType;
                _smsModel.pSMSDb = SMSDb.OPERATE;
                _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                _smsModel.ActionType = 'I';
                _smsModel.RowID = 1;
                _smsModel.pData = Transform.ToXML<SMSOperateCustStatusModel>(_resultList).InnerXml;
                _smsModel.pOperateCustStatusModel = _rp.wLst.FirstOrDefault().CastWithPropertyNames<SMSOperateCustStatusModel>();
                _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
                smsModelList.Add(_smsModel);
                //}
                SendSMSOperateDb(smsModelList);
            }
        }


        private void LoadSmsTypeList() {
            SmsTypeList = new ObservableCollection<Option>() {
                new Option() { Key="2", Title="開場 " + SMSTemplateType.SMS_OPERATE_RM_OPEN.ToString()},
                new Option() { Key="3", Title="修改 " + SMSTemplateType.SMS_OPERATE_RM_OPENCONT.ToString()},
                new Option() { Key="5", Title="加彩 " + SMSTemplateType.SMS_OPERATE_RM_ADDCAPITAL.ToString()},
                new Option() { Key="6", Title="要求離場 " + SMSTemplateType.SMS_OPERATE_RM_CLOSECONT.ToString()},
                new Option() { Key="7", Title="修改佔成 " + SMSTemplateType.SMS_OPERATE_RM_UPRATIO.ToString()},
                new Option() { Key="10", Title="已離場 " + SMSTemplateType.SMS_OPERATE_RM_CLOSE.ToString()},
                new Option() { Key="11", Title="己結算 " + SMSTemplateType.SMS_OPERATE_RM_SETTLE_CU.ToString()}
            };
        }

        private void SendSMS(List<GetOperateTranDtlResult> pResult, string pStatusOperate) {
            // Operate Status 
            // 1 設定中, 2 要求開場, 
            // 3 要求修改, 4 要求取消, 5 要求加彩, 6 要求離場
            // 9 已取消, 10 已離場, 11 己結算

            string _smsType = "";

            switch (pStatusOperate) {

                case "2":
                    _smsType = SMSTemplateType.SMS_OPERATE_RM_OPEN;
                    break;
                case "3":
                    _smsType = SMSTemplateType.SMS_OPERATE_RM_OPENCONT;
                    break;
                case "5":
                    _smsType = SMSTemplateType.SMS_OPERATE_RM_ADDCAPITAL;
                    break;
                case "6":
                    _smsType = SMSTemplateType.SMS_OPERATE_RM_CLOSECONT;
                    break;
                case "7":
                    _smsType = SMSTemplateType.SMS_OPERATE_RM_UPRATIO;
                    break;
                case "10":
                    _smsType = SMSTemplateType.SMS_OPERATE_RM_CLOSE;
                    break;
                case "11":
                    _smsType = SMSTemplateType.SMS_OPERATE_RM_SETTLE_CU;
                    break;
            }
            System.Windows.MessageBox.Show(string.Format("StatusOperate = {0},_smsType={1}", _StatusOperate, _smsType.ToString()));
            if (!string.IsNullOrEmpty(_smsType)) {
                List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();

                foreach (GetOperateTranDtlResult _tmp in pResult) {
                    Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                    _smsModel.wAgentCodeIn = "1000010209";
                    _smsModel.SMSType = _smsType;
                    _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                    _smsModel.ActionType = 'I';
                    _smsModel.RowID = _tmp.RowID;
                    _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
                    _smsModel.pSectionNo = SectionNo;
                    _smsModel.pIsUpdateRatio = IsUpdateRatio;
                    smsModelList.Add(_smsModel);
                }
                SendSMSOperateDb(smsModelList);
            }
        }
        #endregion
    }
}
