using CRM.Master.MasterService;
using CRM.Master.Service;
using CRM.Share.Global.Constants;
using CRM.Share.Global.OptionLst;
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
namespace CRM.Master.ViewModel {
    /// <summary>
    /// CRM > 基本管理 > 證件簽發地管理
    /// </summary>
    public class AirportDtlViewModel : ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucUpdatedbyVM != null) {
                __ucUpdatedbyVM.Cleanup();
            }
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<AirportDtlViewModel>(TypeKey);
            /**************************************************************/
        }


        #region private properties
        private IMasterRepository __repository;
        private GetAirportResult _oldGetAirportResult;
        #endregion private properties

        private ObservableCollection<Option> __airportCityLst;
        public ObservableCollection<Option> AirportCityLst {
            get { return this.__airportCityLst; }
            set {
                Set(() => AirportCityLst, ref __airportCityLst, value);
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

        private GetAirportResult __AirportResultData;
        public GetAirportResult AirportResultData {
            get { return __AirportResultData; }
            set {
                Set(() => AirportResultData, ref __AirportResultData, value);
            }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
            }
        }
        private Int32? __sequenceNo;
        public Int32? SequenceNo {
            get { return __sequenceNo; }
            set {
                Set(() => SequenceNo, ref __sequenceNo, value);
            }
        }

        private GetAirportResult[] __AirportResultLst;
        public GetAirportResult[] AirportResultDataLst {
            get { return __AirportResultLst; }
            set {
                Set(() => AirportResultDataLst, ref __AirportResultLst, value);
            }
        }

        private bool __isActive;
        public bool IsActive {
            get { return __isActive; }
            set {
                Set(() => IsActive, ref __isActive, value);
            }
        }
        private string __cityName;
        public string CityName {
            get { return __cityName; }
            set {
                Set(() => CityName, ref __cityName, value);
            }
        }
        private Option __selectedCity;
        public Option SelectedCity {
            get { return this.__selectedCity; }
            set {
                Set(() => SelectedCity, ref __selectedCity, value);
                if (AirportResultData != null) {
                    AirportResultData.wCity = value != null ? value.Key : string.Empty;
                }
            }
        }
        public AirportDtlViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.AIRPORTDTL;
            ModuleTitle = "AIRPORTDTL";
            TitleName = Lang.typeAIRPORTDTL_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);
            AirportResultData = new GetAirportResult();
            _oldGetAirportResult = new GetAirportResult();

            AirportResultData.wStatus = (char)Status.Active;
            _oldGetAirportResult.wStatus = AirportResultData.wStatus;
            IsActive = true;
            LoadDropDown();
            LoadAirportData();
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                GetAirportResult _getAirportResult = ParamIn.bData as GetAirportResult;
                _oldGetAirportResult = (GetAirportResult)RollsMary.Share.Utils.CloneObject(ParamIn.bData);
                if (_getAirportResult != null) {
                    if (_getAirportResult.wStatus.Equals((char)Status.Terminate)) {
                        IsActive = false;
                        Set_CommandEnable(CommandLst.ResetCommand, false);
                    }
                    AirportResultData.RowID = _getAirportResult.RowID;
                    AirportResultData.wCName = _getAirportResult.wCName;
                    AirportResultData.wEName = _getAirportResult.wEName;
                    AirportResultData.wCode = _getAirportResult.wCode;
                    AirportResultData.wCity = _getAirportResult.wCity;
                    if (AirportCityLst != null && AirportCityLst.Count > 0 && AirportResultData.wCity != null) {
                        SelectedCity = AirportCityLst.Where(obj => obj.Key == AirportResultData.wCity).FirstOrDefault();
                    }
                    AirportResultData.wRemark = _getAirportResult.wRemark;
                    SequenceNo = _getAirportResult.wSeqNo;
                    AirportResultData.wStatus = _getAirportResult.wStatus;
                    UcUpdatedbyVM.wUpdByCName = _getAirportResult.wUpdByCName;
                    UcUpdatedbyVM.wUpdDt = _getAirportResult.wUpdDt;
                    UcUpdatedbyVM.wCreateDate = _getAirportResult.wCrtDt;
                    UcUpdatedbyVM.wCreatedByCName = _getAirportResult.wCreatedByCName;
                    UcUpdatedbyVM.IsShow = true;
                }
            } else if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                ObservableCollection<GetAirportResult> record = ParamIn.bData as ObservableCollection<GetAirportResult>;
                if (record != null && record.Count > 0) {
                    AirportResultData.wSeqNo = record.Max(obj => obj.wSeqNo) + 1;// (from obj in record select obj.wSeqNo).fir
                    SequenceNo = record.Max(obj => obj.wSeqNo) + 1;
                } else {
                    AirportResultData.wSeqNo = 1;
                    SequenceNo = 1;
                }
                _oldGetAirportResult.wSeqNo = AirportResultData.wSeqNo;

                UcUpdatedbyVM.IsShow = false;

            }
            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete &&
               (string.Equals(AirportResultData.wStatus.ToString(), "P", StringComparison.OrdinalIgnoreCase) ||
               string.Equals(AirportResultData.wStatus.ToString(), "A", StringComparison.OrdinalIgnoreCase)));
            base.Preload();
        }

        #region Command

        #region ResetCommand
        public override void Run_ResetCommand() {
            AirportResultData = new GetAirportResult();
            base.Run_ResetCommand();
        }
        #endregion

        #region SaveCommand
        public override bool Before_SaveCommand() {
            //城市
            if (SelectedCity == null) {
                if (!string.IsNullOrWhiteSpace(CityName) && AirportCityLst != null && AirportCityLst.Count > 0) {
                    if (AirportCityLst.Where(obj => obj.Title == CityName).ToList().Count == 0) {
                        CityName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wCity)));
                        return false;
                    } else {
                        SelectedCity = AirportCityLst.Where(dl => dl.Title == CityName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(CityName) && (AirportCityLst == null || AirportCityLst.Count == 0)) {
                    CityName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wCity)));
                    return false;
                }
            }
            if (string.IsNullOrEmpty(AirportResultData.wCName) || AirportResultData.wCName.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wAirport, " " + Lang.wCName)));
                return false;
            } else if (string.IsNullOrEmpty(AirportResultData.wEName) || AirportResultData.wEName.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wAirport, " " + Lang.wEName)));
                return false;
            } else if (string.IsNullOrEmpty(AirportResultData.wCode) || AirportResultData.wCode.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wAirport, " " + Lang.wCode)));
                return false;
            } else if (string.IsNullOrEmpty(AirportResultData.wCity)) {
                ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.wAirport, " " + Lang.msgCityError)));
                return false;
            } else if (AirportResultData.wStatus == null) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wAirport, " " + Lang.wStatus)));
                return false;
            } else if (SequenceNo == null || SequenceNo.Equals(0)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wAirport, " " + Lang.wSeqNo)));
                return false;
            }/* else if (string.IsNullOrEmpty(AirportResultData.wSeqNo.ToString())) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wAirport, " " + Lang.wSeqNo)));
                return false;
            }*/

            if (!BeforeSaveAirportData()) {
                return false;
            }

            return base.Before_SaveCommand();
        }

        private bool BeforeSaveAirportData() {

            if (AirportResultDataLst != null && AirportResultDataLst.Length > 0) {
                if (AirportResultDataLst.Any(x => (x.wCName.ToLower() == AirportResultData.wCName.ToLower()) && x.RowID != AirportResultData.RowID)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.msgDuplicatedRec, string.Concat(Lang.wAirport, " " + Lang.wCName)));
                    return false;
                } else if (AirportResultDataLst.Any(x => (x.wEName.ToLower() == AirportResultData.wEName.ToLower()) && x.RowID != AirportResultData.RowID)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.msgDuplicatedRec, string.Concat(Lang.wAirport, " " + Lang.wEName)));
                    return false;
                } else if (AirportResultDataLst.Any(x => (x.wCode.ToLower() == AirportResultData.wCode.ToLower()) && x.RowID != AirportResultData.RowID)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.msgDuplicatedRec, string.Concat(Lang.wAirport, " " + Lang.wCode)));
                    return false;
                }
            }

            return true;
        }

        public override void Run_SaveCommand() {
            try {
                List<SetAirportResult> list = new List<SetAirportResult>();

                SetAirportResult _result = new SetAirportResult {
                    RowID = AirportResultData.RowID,
                    wCName = AirportResultData.wCName,
                    wEName = AirportResultData.wEName,
                    wCode = AirportResultData.wCode,
                    wCity = AirportResultData.wCity,
                    wRemark = string.IsNullOrEmpty(AirportResultData.wRemark) ? string.Empty : AirportResultData.wRemark,
                    wSeqNo = (int)SequenceNo,
                    wStatus = AirportResultData.wStatus,
                    wUpdBy = base.UpdateUserRid ?? 0,
                    wUpdDt = DateTime.Now,
                };


                list.Add(_result);

                SetAirportRt rt = new SetAirportRt();
                rt.bIp = LoginInfo.wCurrentIp;
                rt.pLst = list.ToArray();
                rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                rt.bMainCompNo = LoginInfo.wCompMainNo;
                SetAirportRp _setAirportRp = __repository.SetAirport(rt, ParamIn.bActionType);
                if (_setAirportRp.msg == "OK") {
                    //机场更新 static AirportList 要重新Load 更新 AirportList
                    AirportList.ClearAirportLst();
                    ShowMessage(DialogType.Information, string.Format("{0} {1} - {2}", "Airport ", ParamIn.bActionType.ToString(), Lang.Msg_SaveSuccess));
                    Run_CloseCommand();
                } else {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Airport ", ParamIn.bActionType.ToString(), _setAirportRp.msg));
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Airport ", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }
        #endregion

        #region CloseCommand
        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                IsDirty = CompareAirportDtl();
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
                GetAirportResult result = _oldGetAirportResult;
                List<SetAirportResult> list = new List<SetAirportResult>();
                list.Add(
                    new SetAirportResult {
                        RowID = result.RowID,
                        wStatus = 'A',
                        wUpdBy = base.UpdateUserRid ?? 0
                    });
                SetAirportRt rt = new SetAirportRt();
                rt.bIp = LoginInfo.wCurrentIp;
                rt.pLst = list.ToArray();
                rt.bActionType = 'D';
                __repository.SetAirport(rt, ActionType.DELETE);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Airport Delete", ex.Message));
            }
            base.Run_DelCommand();
            base.Run_CloseCommand();
        }
        #endregion

        #endregion

        private bool CompareAirportDtl() {
            if (_oldGetAirportResult.wCity != AirportResultData.wCity)
                return true;
            else if (_oldGetAirportResult.wCode != AirportResultData.wCode)
                return true;
            else if (_oldGetAirportResult.wCName != AirportResultData.wCName)
                return true;
            else if (_oldGetAirportResult.wEName != AirportResultData.wEName)
                return true;
            else if (_oldGetAirportResult.wRemark != AirportResultData.wRemark)
                return true;
            else if (_oldGetAirportResult.wSeqNo != SequenceNo)
                return true;
            else if (_oldGetAirportResult.wStatus != AirportResultData.wStatus)
                return true;

            return false;
        }

        private void LoadDropDown() {

            AirportCityLst = Helper.Utils.GetLookupList("CITY");
            ObservableCollection<Option> statusList = new ObservableCollection<Option>();
            foreach (Option result in CRMStatusOptionLst.Options)
                statusList.Add(new Option { Title = result.Title, Key = result.Key.ToString() });
            StatusLst = statusList;
        }

        private async void LoadAirportData() {
            IsBusy = true;

            try {
                GetAirportRt _rt = new GetAirportRt() {
                    pLangcd = LoginInfo.wUsrSysLang,
                    bPageNum = 1,
                    bPageSize = 9999,
                    bIp = LoginInfo.wCurrentIp
                };
                GetAirportRp _u = await __repository.GetAirportAsync(_rt);
                if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                    AirportResultDataLst = _u.wLst;
                }

            } catch (Exception ex) {

                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }

        }


    }
}
