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
    public class SpecialSMSEditViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<SpecialSMSEditViewModel>(TypeKey);
        }

        private MasterRepository _repository = new MasterRepository();

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.SPECIALSMSEDIT;
            SetDtlTitleName(Lang.typeSPECIALSMSEDIT_Core);
            //@@ ModuleTitle = this.TitleName;
            base.Set_ViewModel();
        }

        public override void Preload() {
            SpecialSMSSetResult = ParamIn.bData as GetSpecialSMSSetLstResult;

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
            if (item.RowID != 0)
                DelUsrTel.Add(item.RowID);
        }

        private GetSpecialSMSSetLstResult _SpecialSMSSetResult;
        public GetSpecialSMSSetLstResult SpecialSMSSetResult { get { return _SpecialSMSSetResult; } set { Set(() => SpecialSMSSetResult, ref _SpecialSMSSetResult, value); } }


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
            GetUsrSMSTel_ByCompNo_ManageRp _rp = await _repository.GetUsrSMSTel_ByCompNo_Manage(new GetUsrSMSTel_ByCompNo_ManageRt() {
                pSMSGrp = SpecialSMSSetResult.wSMSGrp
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
            SetUsrSMSTelRt pRt = new SetUsrSMSTelRt();
            List<GetUsrSMSTel_ByCompNo_ManageResult> tmpData = new List<GetUsrSMSTel_ByCompNo_ManageResult>();

            foreach (SMSTelModel model in UsrTel_Display.Where(m => !string.IsNullOrWhiteSpace(m.wTel))) {
                if (model.RowID == 0) {
                    tmpData.Add(new GetUsrSMSTel_ByCompNo_ManageResult() { RowID = 0, wDialCode = model.wDialCode, wTel = model.wTel, wType = SpecialSMSSetResult.wUserType, wSMSGrp = SpecialSMSSetResult.wSMSGrp, RecordState = "I" });
                } else {
                    tmpData.Add(new GetUsrSMSTel_ByCompNo_ManageResult() { RowID = model.RowID, wDialCode = model.wDialCode, wTel = model.wTel, wType = SpecialSMSSetResult.wUserType, wSMSGrp = SpecialSMSSetResult.wSMSGrp, RecordState = "U" });
                }
            }
            foreach (long id in DelUsrTel) {
                tmpData.Add(new GetUsrSMSTel_ByCompNo_ManageResult() { RowID = id, wType = SpecialSMSSetResult.wUserType, wSMSGrp = SpecialSMSSetResult.wSMSGrp, RecordState = "D" });
            }

            pRt.pData = tmpData.ToArray();
            pRt.bMainCompNo = LoginInfo.wCompMainNo;
            string _rtn_Tel = await _repository.SetUsrSMSTel(pRt);
            if (_rtn_Tel == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                base.Run_CloseCommand();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn_Tel);
            }
        }

        #endregion
    }

}