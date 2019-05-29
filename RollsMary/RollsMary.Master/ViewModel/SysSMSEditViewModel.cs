using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Master.MasterService;
using RollsMary.Master.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Master.ViewModel {
    public class SysSMSEditViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<SysSMSEditViewModel>(TypeKey);
        }

        private MasterRepository _repository = new MasterRepository();

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.SYSSMSEDIT;
            SetDtlTitleName(Lang.typeSYSSMSEDIT_Core);
            //@@ ModuleTitle = this.TitleName;
            base.Set_ViewModel();
        }

        public override void Preload() {
            UsrTel = new DataList<GetUsrSMSTel_ByCompNo_ManageResult>();
            UsrTel_Display = new ObservableCollection<SMSTelModel>();

            LoadData();
            base.Preload();
        }

        public ICommand _AddTel;
        public ICommand AddTel {
            get {
                if (_AddTel == null) {
                    _AddTel = new RelayCommand(
                       () => this.OnAddTelCommand(),
                      () => true);
                }
                return _AddTel;
            }
        }

        public ICommand _DelTel;
        public ICommand DelTel {
            get {
                if (_DelTel == null) {
                    _DelTel = new RelayCommand<SMSTelModel>(
                       (param) => this.OnDelTelCommand(param));
                }
                return _DelTel;
            }
        }

        private DataList<GetUsrSMSTel_ByCompNo_ManageResult> __UsrTel;
        public DataList<GetUsrSMSTel_ByCompNo_ManageResult> UsrTel {
            get { return __UsrTel; }
            set {
                Set(() => UsrTel, ref __UsrTel, value);
            }
        }

        private List<long> DelUsrTel = new List<long>();
        private ObservableCollection<SMSTelModel> __UsrTel_Display;
        public ObservableCollection<SMSTelModel> UsrTel_Display {
            get { return __UsrTel_Display; }
            set {
                Set(() => UsrTel_Display, ref __UsrTel_Display, value);
            }
        }

        public List<Share.Models.CountryCodeModel> CountryData { get { return SysInfo.CountryCode; } }
        private void OnAddTelCommand() {
            UsrTel_Display.Add(new SMSTelModel() { wDialCode = "86" });
        }

        private void OnDelTelCommand(SMSTelModel item) {
            UsrTel_Display.Remove(item);
            if (item.RowID != null)
                DelUsrTel.Add(item.RowID);
        }

        private GetSysTable_ByItemCode_EditResult _sysSMSTableResult;
        public GetSysTable_ByItemCode_EditResult SysSMSTableResult { get { return _sysSMSTableResult; } set { Set(() => SysSMSTableResult, ref _sysSMSTableResult, value); } }


        //Command Function
        public override bool Before_SaveCommand() {
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        #region Function
        private async void LoadData() {
            GetSysTableEditRp _u = await _repository.GetSysTable_ByItemCode(new GetSysTable_ByItemCode_EditRt { pItemCode = (ParamIn == null) ? "" : ((GetSysTableLstResult)ParamIn.bData).wItemCode });
            if (_u.msg == "OK") {
                SysSMSTableResult = _u.wLst.FirstOrDefault();
                LoadSMSTel_Tel(SysSMSTableResult.wItemCode);
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
            }

        }
        private async void LoadSMSTel_Tel(string pItemCode) {
            GetSMSItemGrp(pItemCode);
            GetUsrSMSTel_ByCompNo_ManageRp _rp = await _repository.GetUsrSMSTel_ByCompNo_Manage(new GetUsrSMSTel_ByCompNo_ManageRt() {
                pSMSGrp = MangeTel.GrpCode
            });
            if (_rp.msg == "OK") {
                UsrTel = new DataList<GetUsrSMSTel_ByCompNo_ManageResult>(_rp.wLst);

                UsrTel_Display = new ObservableCollection<SMSTelModel>();
                foreach (var item in UsrTel) {
                    var _DisplayData = UsrTel_Display.Where(q => q.wTel == item.wTel);
                    if (!_DisplayData.Any()) {
                        UsrTel_Display.Add(new SMSTelModel() { wTel = item.wTel, wDialCode = item.wDialCode, RowID = item.RowID });
                    }
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rp.msg);
            }
        }

        private async void SaveData() {
            string _wTel = "";
            SetUsrSMSTelRt pRt = new SetUsrSMSTelRt();
            List<GetUsrSMSTel_ByCompNo_ManageResult> tmpData = new List<GetUsrSMSTel_ByCompNo_ManageResult>();
            //pRt.pData
            foreach (SMSTelModel model in UsrTel_Display) {
                _wTel += (string.IsNullOrEmpty(_wTel) ? "+" : ",+") + model.wDialCode + "-" + model.wTel;
                if (model.RowID == null || model.RowID == 0) {
                    tmpData.Add(new GetUsrSMSTel_ByCompNo_ManageResult() { RowID = 0, wDialCode = model.wDialCode, wTel = model.wTel, wType = MangeTel.Type, wSMSGrp = MangeTel.GrpCode, RecordState = "I" });
                } else {
                    tmpData.Add(new GetUsrSMSTel_ByCompNo_ManageResult() { RowID = model.RowID, wDialCode = model.wDialCode, wTel = model.wTel, wType = MangeTel.Type, wSMSGrp = MangeTel.GrpCode, RecordState = "U" });
                }
            }
            foreach (long id in DelUsrTel) {
                tmpData.Add(new GetUsrSMSTel_ByCompNo_ManageResult() { RowID = id, wType = MangeTel.Type, wSMSGrp = MangeTel.GrpCode, RecordState = "D" });
            }


            GetSysTableLstResult _SysTableResult = ParamIn.bData as GetSysTableLstResult;
            List<GetSysTableLstResult> _SetData = new List<GetSysTableLstResult>();
            _SysTableResult.wValue = _wTel;
            _SysTableResult.wDesc = SysSMSTableResult.wDesc;
            _SetData.Add(_SysTableResult);

            SetBaseRp _rtn = await _repository.SetSysTable(_SetData, 'U');
            if (_rtn.msg == "OK") {
                pRt.pData = tmpData.ToArray();
                pRt.bMainCompNo = LoginInfo.wCompMainNo;
                string _rtn_Tel = await _repository.SetUsrSMSTel(pRt);
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                base.Run_CloseCommand();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn);
            }
        }

        private void GetSMSItemGrp(string pItemCode) {
            // SMS Group mapping
            switch (pItemCode) {
                case "OVERSEA_STAFF_SMS":
                    MangeTel.Type = "MANAGE";
                    MangeTel.GrpCode = "SMS_GRP_OVERSEA_STAFF";
                    break;

                case "OVERSEA_MANAGE_TOURSMS":
                    MangeTel.Type = "MANAGE";
                    MangeTel.GrpCode = "SMS_GRP_OVERSEA_MANAGE_TOUR";
                    break;

                case "MARKETING_STAFF_SMS":
                    MangeTel.Type = "MANAGE";
                    MangeTel.GrpCode = "SMS_GRP_MARKETING_STAFF";
                    break;

                case "XZHighChipBal":
                    MangeTel.Type = "MANAGE";
                    MangeTel.GrpCode = "SMS_GRP_HIGHCHIPBAL";
                    break;

                case "SHARE_CHANGE_MANAGE_SMS":
                    MangeTel.Type = "MANAGE";
                    MangeTel.GrpCode = "SMS_GRP_SHARE_CHANGE_MANAGE";
                    break;

                case "ITADMIN_SMS":
                    MangeTel.Type = "MANAGE";
                    MangeTel.GrpCode = "SMS_GRP_ITADMIN";
                    break;

                case "STAFF_CASHROLLSMS":
                    MangeTel.Type = "MANAGE";
                    MangeTel.GrpCode = "SMS_GRP_STAFF_CASHROLLSMS";
                    break;

                case "FOREIGN_MANAGE_MARKER_SMS":
                    MangeTel.Type = "MANAGE";
                    MangeTel.GrpCode = "SMS_GRP_FOREIGN_MANAGE_MARKER";
                    break;
            }
        }

        #endregion
    }

    public class MangeTel : object {
        public static string Type { get; set; }
        public static string GrpCode { get; set; }
    }
}