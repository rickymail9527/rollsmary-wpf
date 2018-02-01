using CRM.Master.MasterService;
using CRM.Master.Service;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;


namespace CRM.Master.ViewModel {

    /// <summary>
    /// CRM > 基本管理 > 證件簽發地管理
    /// </summary>
    public class PreferenceTypeDtlViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PreferenceTypeDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #region private properties
        private IMasterRepository _repository;
        private GetPersonPreferenceResult _oldPersonPreferenceResult;
        #endregion private properties

        //private UcUpdatedbyViewModel __ucUpdatedbyVM;
        //public UcUpdatedbyViewModel UcUpdatedbyVM
        //{
        //    get
        //    {
        //        //Load when using control
        //        if (__ucUpdatedbyVM == null)
        //        {
        //            __ucUpdatedbyVM = new UcUpdatedbyViewModel();
        //        }
        //        return __ucUpdatedbyVM;
        //    }
        //}

        private ObservableCollection<Option> _casinoCard;
        public ObservableCollection<Option> CasinoCard {
            get { return this._casinoCard; }
            set {
                Set(() => CasinoCard, ref _casinoCard, value);
                RaisePropertyChanged("CasinoCard");
            }
        }
        private GetPersonPreferenceResult __personPreferenceResultData;
        public GetPersonPreferenceResult PersonPreferenceResultData {
            get { return __personPreferenceResultData; }
            set {
                Set(() => PersonPreferenceResultData, ref __personPreferenceResultData, value);
                RaisePropertyChanged("PersonPreferenceResultData");
            }
        }

        public PreferenceTypeDtlViewModel(IMasterRepository pRepository) {
            _repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.PREFERENCETYPEDTL;
            ModuleTitle = "PREFERENCETYPEDTL";
            TitleName = Lang.typePREFERENCETYPEDTL_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);

            _oldPersonPreferenceResult = new GetPersonPreferenceResult();
            PersonPreferenceResultData = new GetPersonPreferenceResult();
            GetPersonPreferenceResult _personPreferenceResult = ParamIn.bData as GetPersonPreferenceResult;

            if (_personPreferenceResult != null) {
                PersonPreferenceResultData.wPersonCName = _personPreferenceResult.wPersonCName;
                _oldPersonPreferenceResult.wPersonCName = PersonPreferenceResultData.wPersonCName;
            }

            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                _oldPersonPreferenceResult = (GetPersonPreferenceResult)RollsMary.Share.Utils.CloneObject(ParamIn.bData);
                if (_personPreferenceResult != null) {
                    PersonPreferenceResultData.RowID = _personPreferenceResult.RowID;
                    PersonPreferenceResultData.wPersonRid = _personPreferenceResult.wPersonRid;
                    PreferenceTypeId = _personPreferenceResult.wPerferenceType;
                    PersonPreferenceResultData.wPerferenceSubType = _personPreferenceResult.wPerferenceSubType;
                    PersonPreferenceResultData.wRemark = _personPreferenceResult.wRemark;
                    PersonPreferenceResultData.wUpdBy = _personPreferenceResult.wUpdBy;
                    PersonPreferenceResultData.wUpdDt = _personPreferenceResult.wUpdDt;
                }
            }
            LoadData();
            base.Preload();
        }

        #region SaveCommand
        public override bool Before_SaveCommand() {
            if (string.IsNullOrEmpty(PersonPreferenceResultData.wPersonCName) || PersonPreferenceResultData.wPersonCName.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.mPersonPreference, " " + Lang.wPersonRID)));
                return false;
            } else if (string.IsNullOrEmpty(PreferenceTypeId) || PreferenceTypeId.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.mPersonPreference, " " + Lang.wPreferenceType)));
                return false;
            } else if (string.IsNullOrEmpty(PersonPreferenceResultData.wPerferenceSubType) || PersonPreferenceResultData.wPerferenceSubType.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.mPersonPreference, " " + Lang.wPreferenceSubtype)));
                return false;
            }

            SetPersonPreference();

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            try {

                ParamIn.bData = PersonPreferenceResultData;
                ParamOut = ParamIn;
                Run_CloseCommand(true);

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Person Travel", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }
        #endregion

        #region CloseCommand
        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                IsDirty = CompareRelationShipDtl();
            }
            return base.Before_CloseCommand();
        }
        #endregion

        #region Data Properties
        private string __preferenceTypeId;
        public string PreferenceTypeId {
            get {
                return __preferenceTypeId;
            }
            set {
                Set(() => PreferenceTypeId, ref __preferenceTypeId, value);
                if (!string.IsNullOrEmpty(__preferenceTypeId)) {
                    LoadPreferenceSubType(__preferenceTypeId);
                }
                RaisePropertyChanged("PreferenceTypeId");
            }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
                RaisePropertyChanged("StatusLst");
            }
        }

        private ObservableCollection<Option> __preferenceTypeLst;
        public ObservableCollection<Option> PreferenceTypeLst {
            get { return this.__preferenceTypeLst; }
            set {
                Set(() => PreferenceTypeLst, ref __preferenceTypeLst, value);
                RaisePropertyChanged("ExpenseTypeLst");
            }
        }

        private ObservableCollection<Option> __preferenceSubTypeLst;
        public ObservableCollection<Option> PreferenceSubTypeLst {
            get { return this.__preferenceSubTypeLst; }
            set {
                Set(() => PreferenceSubTypeLst, ref __preferenceSubTypeLst, value);
                RaisePropertyChanged("ExpenseTypeLst");
            }
        }

        private ObservableCollection<GetPreferenceTypeResult> __preferenceTypeResultData;
        public ObservableCollection<GetPreferenceTypeResult> PreferenceTypeResultData {
            get { return __preferenceTypeResultData; }
            set { Set(() => PreferenceTypeResultData, ref __preferenceTypeResultData, value); }
        }

        private ObservableCollection<GetPreferenceSubtypeResult> __preferenceSubTypeResultData;
        public ObservableCollection<GetPreferenceSubtypeResult> PreferenceSubTypeResultData {
            get { return __preferenceSubTypeResultData; }
            set { Set(() => PreferenceSubTypeResultData, ref __preferenceSubTypeResultData, value); }
        }

        #endregion

        #region private Functions
        private bool CompareRelationShipDtl() {
            if (PersonPreferenceResultData.wPerferenceSubType != _oldPersonPreferenceResult.wPerferenceSubType)
                return true;
            else if (PreferenceTypeId != _oldPersonPreferenceResult.wPerferenceType)
                return true;
            else if (PersonPreferenceResultData.wPersonCName != _oldPersonPreferenceResult.wPersonCName)
                return true;
            else if (PersonPreferenceResultData.wPersonEName != _oldPersonPreferenceResult.wPersonEName)
                return true;
            else if (PersonPreferenceResultData.wPersonRid != _oldPersonPreferenceResult.wPersonRid)
                return true;
            else if (PersonPreferenceResultData.wRemark != _oldPersonPreferenceResult.wRemark)
                return true;

            return false;
        }
        private void LoadData() {
            IsBusy = true;
            try {

                //Load Status
                StatusLst = Helper.Utils.GetLookupList("COMMON_STATUS");

                //Load Preference types
                ObservableCollection<Option> preferenceTypeLst = new ObservableCollection<Option>();
                GetPreferenceTypeRp getPreferenceTypeRp = _repository.GetPreferenceType(new GetPreferenceTypeRt { bLangCd = LoginInfo.wUsrSysLang, pwStatus = "A", bIp = LoginInfo.wCurrentIp });
                preferenceTypeLst.Add(new Option { Title = string.Empty, Key = "" });
                if (getPreferenceTypeRp.msg.Equals("OK") && getPreferenceTypeRp.wRecordCount > 0) {
                    foreach (GetPreferenceTypeResult result in getPreferenceTypeRp.wLst)
                        preferenceTypeLst.Add(new Option { Title = result.wCode + " - " + result.wName, Key = result.RowID.ToString() });
                }
                PreferenceTypeLst = preferenceTypeLst;


            } catch (Exception ex) {

                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadPreferenceSubType(string preferenceTypeId) {
            IsBusy = true;
            try {
                //Load Preference types
                if (!string.IsNullOrEmpty(preferenceTypeId)) {
                    ObservableCollection<Option> preferenceSubTypeLst = new ObservableCollection<Option>();
                    GetPreferenceSubtypeRp getPreferenceSubtypeRp = _repository.GetPreferenceSubtype(new GetPreferenceSubtypeRt { pwPreferenceTypeId = Convert.ToInt64(preferenceTypeId), bLangCd = LoginInfo.wUsrSysLang, pwStatus = "A", bIp = LoginInfo.wCurrentIp });
                    preferenceSubTypeLst.Add(new Option { Title = string.Empty, Key = "" });
                    if (getPreferenceSubtypeRp.msg.Equals("OK") && getPreferenceSubtypeRp.wRecordCount > 0) {
                        foreach (GetPreferenceSubtypeResult result in getPreferenceSubtypeRp.wLst)
                            preferenceSubTypeLst.Add(new Option { Title = result.wCode + " - " + result.wName, Key = result.RowID.ToString() });
                    }
                    PreferenceSubTypeLst = preferenceSubTypeLst;
                }
            } catch (Exception ex) {

                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void SetPersonPreference() {
            if (PersonPreferenceResultData == null) {
                PersonPreferenceResultData = new GetPersonPreferenceResult();
            }

            if (string.IsNullOrEmpty(PersonPreferenceResultData.wPerferenceType)) {
                PersonPreferenceResultData.wPerferenceType = "";
            }
            if (PersonPreferenceResultData.wSeqNo == null) {
                PersonPreferenceResultData.wSeqNo = 0;
            }
            if (PreferenceTypeLst != null && PreferenceTypeLst.Count > 0 && (!string.IsNullOrEmpty(PreferenceTypeId))) {
                if (PreferenceTypeLst.Where(objRelationPerson => objRelationPerson.Key.ToLower().Equals(PreferenceTypeId.ToString().ToLower())).FirstOrDefault() != null) {
                    PersonPreferenceResultData.wPerferenceTypeName = PreferenceTypeLst.Where(objRelation => objRelation.Key.ToLower().Equals(PreferenceTypeId.ToString().ToLower())).FirstOrDefault().Title;
                }
            }

            if (PreferenceSubTypeLst != null && PreferenceSubTypeLst.Count > 0 && (!string.IsNullOrEmpty(PersonPreferenceResultData.wPerferenceSubType))) {
                if (PreferenceSubTypeLst.Where(objRelation => objRelation.Key.ToLower().Equals(PersonPreferenceResultData.wPerferenceSubType.ToLower())).FirstOrDefault() != null) {
                    PersonPreferenceResultData.wPerferenceSubTypeName = PreferenceSubTypeLst.Where(objRelation => objRelation.Key.ToLower().Equals(PersonPreferenceResultData.wPerferenceSubType.ToLower())).FirstOrDefault().Title;
                }
            }
            if (string.IsNullOrEmpty(PersonPreferenceResultData.wRemark)) {
                PersonPreferenceResultData.wRemark = "";
            }

            PersonPreferenceResultData.wPerferenceType = PreferenceTypeId;
            PersonPreferenceResultData.wCrtBy = base.UpdateUserRid ?? 0;
            PersonPreferenceResultData.wCrtDt = DateTime.Now;
            PersonPreferenceResultData.wUpdBy = base.UpdateUserRid ?? 0;
            PersonPreferenceResultData.wUpdDt = DateTime.Now;
        }
        #endregion

    }
}
