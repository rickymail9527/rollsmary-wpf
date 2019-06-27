using CRM.Master.MasterService;
using CRM.Master.Service;
using CRM.Share.Global.Constants;
using CRM.Share.ViewModel;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Text.RegularExpressions;

namespace CRM.Master.ViewModel {
    public class SpaSettingsDtlViewModel : ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucUpdatedbyVM != null) {
                __ucUpdatedbyVM.Cleanup();
            }
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<SpaSettingsDtlViewModel>(TypeKey);
            /**************************************************************/
        }

        #region Constructor
        public SpaSettingsDtlViewModel() {
            __repository = new MasterRepository();
            SpaDetailResultData = new GetSpaDetailResult();
        }
        #endregion
        private IMasterRepository __repository;
        private GetSpaDetailResult _oldGetSpaDetailResult;

        #region Data Binding
        private String __telephone;
        public string Telephone {
            get {
                return __telephone;
            }
            set {
                string _pattern = @"\+{1}([0-9]{1,3})-[0-9]*$\;?";
                string _pattern1 = "^[0-9]*$";
                if (string.IsNullOrEmpty(value) || Regex.IsMatch(value, _pattern) && value.TakeWhile(c => c == '+').Count() == 1) {
                    Set(() => Telephone, ref __telephone, value);
                } else if (string.IsNullOrEmpty(value) || Regex.IsMatch(value, _pattern1)) {
                    CRM.Share.Helper.Utils.SetTelCountryCode(ref value);
                    Set(() => Telephone, ref __telephone, value);
                } else {
                    ShowMessage(DialogType.Warning, Lang.msgErrIncorrectPhoneFormat);
                    Set(() => Telephone, ref __telephone, "");
                }
            }
        }
        private ObservableCollection<Option> _statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this._statusLst; }
            set {
                Set(() => StatusLst, ref _statusLst, value);
            }
        }

        private ObservableCollection<Option> __hotelLst;
        public ObservableCollection<Option> HotelLst {
            get { return this.__hotelLst; }
            set {
                Set(() => HotelLst, ref __hotelLst, value);
            }
        }

        private string __createdBy;
        public string CreatedBy {
            get { return __createdBy; }
            set {
                Set(() => CreatedBy, ref __createdBy, value);
            }
        }

        private UcUpdatedbyViewModel __ucUpdatedbyVM;
        public UcUpdatedbyViewModel UcUpdatedbyVM {
            get {
                //Load when using control
                if (__ucUpdatedbyVM == null) {
                    __ucUpdatedbyVM = new UcUpdatedbyViewModel();
                }
                return __ucUpdatedbyVM;
            }
        }

        private Int32? __sequenceNo;
        public Int32? SequenceNo {
            get { return __sequenceNo; }
            set {
                Set(() => SequenceNo, ref __sequenceNo, value);
            }
        }

        private GetSpaDetailResult __SpaDetailResultData;
        public GetSpaDetailResult SpaDetailResultData {
            get { return __SpaDetailResultData; }
            set {
                Set(() => SpaDetailResultData, ref __SpaDetailResultData, value);
                RaisePropertyChanged("RouteResultData");
            }
        }
        private bool __isActive;
        public bool IsActive {
            get { return __isActive; }
            set {
                Set(() => IsActive, ref __isActive, value);
            }
        }

        private string __hotelName;
        public string HotelName {
            get {
                return __hotelName;
            }
            set {
                Set(() => HotelName, ref __hotelName, value);
            }
        }
        private Option __selectedHotel;
        public Option SelectedHotel {
            get { return this.__selectedHotel; }
            set {
                Set(() => SelectedHotel, ref __selectedHotel, value);
                if (SpaDetailResultData != null) {
                    SpaDetailResultData.wHotelRid = value != null ? Convert.ToInt64(value.Key) : 0;
                }
            }
        }
        #endregion

        #region public function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.SPADTL;
            ModuleTitle = "SPADTL";
            TitleName = Lang.typeSPA_Core;
            base.Set_ViewModel();
        }

        #endregion

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);
            LoadHotelList();
            LoadStatusList();
            SpaDetailResultData.wStatus = (char)Status.Active;

            IsActive = true;
            _oldGetSpaDetailResult = new GetSpaDetailResult();
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                GetSpaDetailResult getSpaDetailResult = ParamIn.bData as GetSpaDetailResult;
                _oldGetSpaDetailResult = ParamIn.bData as GetSpaDetailResult;
                if (getSpaDetailResult != null) {
                    SpaDetailResultData.RowID = getSpaDetailResult.RowID;
                    SpaDetailResultData.wName = getSpaDetailResult.wName;
                    if (getSpaDetailResult.wPhone.Equals(0)) {
                        Telephone = "";
                    }
                    if (getSpaDetailResult.wStatus.Equals((char)Status.Terminate)) {
                        IsActive = false;
                        Set_CommandEnable(CommandLst.ResetCommand, false);
                    }
                    SpaDetailResultData.wPhone = getSpaDetailResult.wPhone;
                    SpaDetailResultData.wHotelRid = getSpaDetailResult.wHotelRid;
                    if (HotelLst != null && HotelLst.Count > 0 && SpaDetailResultData.wHotelRid > 0) {
                        SelectedHotel = HotelLst.Where(obj => obj.Key == SpaDetailResultData.wHotelRid.ToString()).FirstOrDefault();
                    }
                    SpaDetailResultData.wAddress = getSpaDetailResult.wAddress;
                    SpaDetailResultData.wWorkHours = getSpaDetailResult.wWorkHours;
                    SpaDetailResultData.wRemark = getSpaDetailResult.wRemark;
                    SpaDetailResultData.wSeqNo = getSpaDetailResult.wSeqNo;
                    SpaDetailResultData.wStatus = getSpaDetailResult.wStatus;
                    Telephone = getSpaDetailResult.wPhone;
                    SequenceNo = getSpaDetailResult.wSeqNo;
                    UcUpdatedbyVM.wUpdByCName = getSpaDetailResult.wUpdByCName;
                    UcUpdatedbyVM.wUpdDt = getSpaDetailResult.wUpdDt;
                    UcUpdatedbyVM.wCreateDate = getSpaDetailResult.wCrtDt;
                    UcUpdatedbyVM.wCreatedByCName = getSpaDetailResult.wCreatedByCName;
                    UcUpdatedbyVM.IsShow = true;
                }

            } else if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                Telephone = "";
                ObservableCollection<GetRoute_MasterResult> record = ParamIn.bData as ObservableCollection<GetRoute_MasterResult>;
                if (record != null && record.Count > 0) {
                    SpaDetailResultData.wSeqNo = record.Max(obj => obj.wSeqNo) + 1;// (from obj in record select obj.wSeqNo).fir
                    SequenceNo = record.Max(obj => obj.wSeqNo) + 1;
                } else {
                    SpaDetailResultData.wSeqNo = 1;
                    SequenceNo = 1;
                }
                UcUpdatedbyVM.IsShow = false;

                _oldGetSpaDetailResult.wPhoneNo = Telephone;
                _oldGetSpaDetailResult.wSeqNo = SequenceNo.GetValueOrDefault();
                _oldGetSpaDetailResult.wStatus = SpaDetailResultData.wStatus;
                SpaDetailResultData.wWorkHours = DateTime.Now.ToString();
            }
            CreatedBy = LoginInfo.wUserId;
            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete &&
               (string.Equals(SpaDetailResultData.wStatus.ToString(), "P", StringComparison.OrdinalIgnoreCase) ||
               string.Equals(SpaDetailResultData.wStatus.ToString(), "A", StringComparison.OrdinalIgnoreCase)));
            base.Preload();
        }

        #region ResetCommand
        public override void Run_ResetCommand() {
            SpaDetailResultData = new GetSpaDetailResult();
            base.Run_ResetCommand();
        }
        #endregion

        #region SaveCommand
        public override bool Before_SaveCommand() {
            //酒店
            if (SelectedHotel == null) {
                if (!string.IsNullOrWhiteSpace(HotelName) && HotelLst != null && HotelLst.Count > 0) {
                    if (HotelLst.Where(obj => obj.Title == HotelName).ToList().Count == 0) {
                        HotelName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wHotel)));
                        return false;
                    } else {
                        SelectedHotel = HotelLst.Where(dl => dl.Title == HotelName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(HotelName) && (HotelLst == null || HotelLst.Count == 0)) {
                    HotelName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wHotel)));
                    return false;
                }
            }
            if (string.IsNullOrEmpty(SpaDetailResultData.wName) || SpaDetailResultData.wName.Trim() == "0") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wSpa, " " + Lang.wSpaName)));
                return false;
            } else if (SpaDetailResultData.wStatus.Equals('\0')) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wSpa, " " + Lang.wStatus)));
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            try {
                List<GetSpaDetailResult> list = new List<GetSpaDetailResult>();
                list.Add(
                     new GetSpaDetailResult {
                         RowID = SpaDetailResultData.RowID,
                         wName = SpaDetailResultData.wName,
                         wPhone = Telephone,
                         wHotelRid = SpaDetailResultData.wHotelRid,
                         wAddress = String.IsNullOrEmpty(SpaDetailResultData.wAddress) ? " " : SpaDetailResultData.wAddress,
                         wWorkHours = String.IsNullOrEmpty(SpaDetailResultData.wWorkHours) ? " " : SpaDetailResultData.wWorkHours,
                         wRemark = String.IsNullOrEmpty(SpaDetailResultData.wRemark) ? " " : SpaDetailResultData.wRemark,
                         wSeqNo = (int)SequenceNo,
                         wStatus = SpaDetailResultData.wStatus,
                         wCrtBy = base.UpdateUserRid ?? 0,
                         wCrtDt = DateTime.Now,
                         wUpdBy = base.UpdateUserRid ?? 0,
                         wUpdDt = DateTime.Now,
                     });
                SetSpaDetailRt rt = new SetSpaDetailRt();
                SetSpaDetailRp rp = new SetSpaDetailRp();
                rt.bIp = LoginInfo.wCurrentIp;
                rt.pLst = list.ToArray();
                rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                rt.bMainCompNo = LoginInfo.wCompMainNo;
                rp = __repository.SetSpaDetail(rt, ParamIn.bActionType);

                if (!rp.msg.Equals("OK") && rp.msg.Contains("50001")) {
                    string _msg = rp.msg.Replace("(50001)", "");
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Route Details ", ParamIn.bActionType.ToString(), _msg));
                } else {
                    Run_CloseCommand();
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Route Details ", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }
        #endregion

        #region CloseCommand
        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                IsDirty = CompareSpaSetting();
            }
            bool result = base.Before_CloseCommand();
            if (!result) {
                Run_Base_Command(CommandLst.SaveCommand);
            }
            return result;
        }
        #endregion

        #region DeleteCommand
        public override void Run_DelCommand() {
            try {
                GetSpaDetailResult result = _oldGetSpaDetailResult;
                List<GetSpaDetailResult> list = new List<GetSpaDetailResult>();
                list.Add(
                    new GetSpaDetailResult {
                        RowID = result.RowID,
                        wStatus = 'A',
                        wCrtDt = result.wCrtDt,
                        wUpdDt = DateTime.Now,
                        wUpdBy = base.UpdateUserRid ?? 0
                    });
                SetSpaDetailRt rt = new SetSpaDetailRt();
                rt.bIp = LoginInfo.wCurrentIp;
                rt.pLst = list.ToArray();
                rt.bActionType = 'D';
                rt.bMainCompNo = LoginInfo.wCompMainNo;
                SetSpaDetailRp rp = __repository.SetSpaDetail(rt, ActionType.DELETE);
                if (rp.msg.Equals("OK")) {
                    base.Run_DelCommand();
                    base.Run_CloseCommand();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Spa Delete", ex.Message));
            }
        }
        #endregion
        private bool CompareSpaSetting() {
            if (SpaDetailResultData.wAddress != _oldGetSpaDetailResult.wAddress)
                return true;
            else if (SpaDetailResultData.wWorkHours != _oldGetSpaDetailResult.wWorkHours)
                return true;
            else if (SpaDetailResultData.wHotelRid != _oldGetSpaDetailResult.wHotelRid)
                return true;
            else if (SpaDetailResultData.wName != _oldGetSpaDetailResult.wName)
                return true;
            else if (SpaDetailResultData.wRemark != _oldGetSpaDetailResult.wRemark)
                return true;
            else if (SpaDetailResultData.wStatus != _oldGetSpaDetailResult.wStatus)
                return true;
            else if (Telephone != _oldGetSpaDetailResult.wPhoneNo)
                return true;
            else if (SpaDetailResultData.wPhone != _oldGetSpaDetailResult.wPhone)
                return true;


            return false;
        }
        private void LoadStatusList() {
            ObservableCollection<Option> statusList = new ObservableCollection<Option>();
            foreach (Option result in CRMStatusOptionLst.Options)
                statusList.Add(new Option { Title = result.Title, Key = result.Key.ToString() });
            StatusLst = statusList;
        }

        private void LoadHotelList() {

            ObservableCollection<Option> _hotelList = new ObservableCollection<Option>();
            GetHotelRt _rt = new GetHotelRt() {
                pStatus = 'A',
                bLangCd = LoginInfo.wUsrSysLang,
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bIp = LoginInfo.wCurrentIp
            };
            GetHotelRp _rp = __repository.GetHotel(_rt);

            _hotelList.Add(new Option { Title = string.Empty, Key = " " });
            if (_rp.msg.Equals("OK") && _rp.wRecordCount > 0) {

                foreach (GetHotel_MasterResult result in _rp.wLst)
                    _hotelList.Add(new Option { Title = result.wHotelCode + " - " + result.wName, Key = result.RowID.ToString() });
            }
            HotelLst = new ObservableCollection<Option>(from i in _hotelList orderby i.Title select i);

        }
    }

}
