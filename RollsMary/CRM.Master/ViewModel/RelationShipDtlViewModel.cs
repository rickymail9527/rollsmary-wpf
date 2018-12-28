using CRM.Master.MasterService;
using CRM.Master.Service;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;

namespace CRM.Master.ViewModel {

    /// <summary>
    /// CRM > 基本管理 > 證件簽發地管理
    /// </summary>
    public class RelationShipDtlViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RelationShipDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #region private properties
        private IMasterRepository _repository;
        private GetPersonRelationshipResult _oldPersonRelationshipResult;
        #endregion private properties

        #region All preoperties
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

        private bool _isShow = true;
        public bool IsShow {
            get { return _isShow; }
            set {
                Set(() => IsShow, ref _isShow, value);
                RaisePropertyChanged("isShow");
            }
        }

        private ObservableCollection<Option> _relationShips;
        public ObservableCollection<Option> RelationShips {
            get { return this._relationShips; }
            set {
                Set(() => RelationShips, ref _relationShips, value);
                RaisePropertyChanged("RelationShip");
            }
        }

        private ObservableCollection<GetPersonAuthByAgentCodeInResult> __PersonRelationshipByAgentCodeInLstData;
        public ObservableCollection<GetPersonAuthByAgentCodeInResult> PersonRelationshipByAgentCodeInLstData {
            get { return __PersonRelationshipByAgentCodeInLstData; }
            set { Set(() => PersonRelationshipByAgentCodeInLstData, ref __PersonRelationshipByAgentCodeInLstData, value); }
        }

        private GetPersonRelationshipResult __PersonRelationshipResultData;
        public GetPersonRelationshipResult PersonRelationshipResultData {
            get { return __PersonRelationshipResultData; }
            set {
                Set(() => PersonRelationshipResultData, ref __PersonRelationshipResultData, value);
                RaisePropertyChanged("PersonRelationshipResultData");
            }
        }

        private List<GetPersonAuthByAgentCodeInResult> _personRelationShipsPersons;
        private List<GetPersonAuthByAgentCodeInResult> _relatedClientNameList;
        public List<GetPersonAuthByAgentCodeInResult> RelatedClientNameList {
            get { return this._relatedClientNameList; }
            set {
                Set(() => RelatedClientNameList, ref _relatedClientNameList, value);
                RaisePropertyChanged("RelatedClientNameList");
            }
        }

        private string __cmbRelatedClientNameText;
        public string cmbRelatedClientNameText {
            get {
                return __cmbRelatedClientNameText;
            }
            set {
                Set(() => cmbRelatedClientNameText, ref __cmbRelatedClientNameText, value);
                RaisePropertyChanged("cmbRelatedClientNameText");
                if (_personRelationShipsPersons != null) {
                    if (!string.IsNullOrEmpty(value))
                        RelatedClientNameList = _personRelationShipsPersons.Where(obj => !string.IsNullOrEmpty(obj.wCName) && obj.wCName.ToLower().IndexOf(value.ToLower()) >= 0).Take(25).ToList();
                    else
                        RelatedClientNameList = _personRelationShipsPersons.Take(25).ToList();
                }
            }
        }

        private GetPersonAuthByAgentCodeInResult __selectedRelatedClient;
        public GetPersonAuthByAgentCodeInResult SelectedRelatedClient {
            get { return this.__selectedRelatedClient; }
            set {
                Set(() => SelectedRelatedClient, ref __selectedRelatedClient, value);
                RaisePropertyChanged("SelectedRelatedClient");
                if (__selectedRelatedClient != null) {
                    PersonRelationshipResultData.wRelatePersonRid = SelectedRelatedClient.RowID;
                    if (PersonRelationshipResultData.wRelatePersonRid == -1) {
                        PersonRelationshipResultData.wRefRID = SelectedRelatedClient.wRefRID;
                    }
                }
            }
        }

        public RelationShipDtlViewModel(IMasterRepository pRepository) {
            _repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.RELATIONSHIPDTL;
            ModuleTitle = "RELATIONSHIPDTL";
            TitleName = Lang.typeRELATIONSHIPDTL_Core; ;
            base.Set_ViewModel();
        }

        private UcAgentViewModel __UcAgentVM;
        public UcAgentViewModel UcAgentVM {
            get {
                if (__UcAgentVM == null) {
                    __UcAgentVM = new UcAgentViewModel(this.FunctionCd);
                    __UcAgentVM.wAgentCodeText = Lang.wAgentCodeIn;
                    __UcAgentVM.IsShowAgentRemark = false;
                    __UcAgentVM.PropertyChanged += UcAgentVM_PropertyChanged;

                }
                return __UcAgentVM;
            }


        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);

            _oldPersonRelationshipResult = new GetPersonRelationshipResult();
            PersonRelationshipResultData = new GetPersonRelationshipResult();
            GetPersonRelationshipResult _personRelationshipResult = ParamIn.bData as GetPersonRelationshipResult;

            if (_personRelationshipResult != null) {
                PersonRelationshipResultData.wPersonRid = _personRelationshipResult.wPersonRid;
                PersonRelationshipResultData.wPersonCName = _personRelationshipResult.wPersonCName;
                _oldPersonRelationshipResult.wPersonCName = PersonRelationshipResultData.wPersonCName;
            }

            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                IsShow = false;
                _oldPersonRelationshipResult = (GetPersonRelationshipResult)RollsMary.Share.Utils.CloneObject(ParamIn.bData);
                if (_personRelationshipResult != null) {
                    PersonRelationshipResultData.RowID = _personRelationshipResult.RowID;
                    //PersonRelationshipResultData.wPersonRID = _personRelationshipResult.wPersonRID;
                    PersonRelationshipResultData.wRelationType = _personRelationshipResult.wRelationType;
                    PersonRelationshipResultData.wRelatePersonRid = _personRelationshipResult.wRelatePersonRid;
                    PersonRelationshipResultData.wRemark = _personRelationshipResult.wRemark;
                    PersonRelationshipResultData.wUpdBy = _personRelationshipResult.wUpdBy;
                    PersonRelationshipResultData.wUpdDt = _personRelationshipResult.wUpdDt;
                    PersonRelationshipResultData.wRelatedPersonCName = _personRelationshipResult.wRelatedPersonCName;
                    PersonRelationshipResultData.wAgentCodeIn = _personRelationshipResult.wAgentCodeIn;
                    PersonRelationshipResultData.wRefRID = _personRelationshipResult.wRefRID;
                    UcAgentVM.IncludeTerminate = "Y";
                    UcAgentVM.wAgentCodeIn = PersonRelationshipResultData.wAgentCodeIn;
                    UcAgentVM.IncludeTerminate = string.Empty;

                    if (!string.IsNullOrEmpty(_personRelationshipResult.wRelatedPersonCName) || _personRelationshipResult.wRelatedPersonCName.Trim() == "") {
                        cmbRelatedClientNameText = _personRelationshipResult.wRelatedPersonCName;
                    }

                }
            }
            LoadRelationShipData();
            base.Preload();
        }

        #endregion

        #region Command

        public override bool Before_SaveCommand() {
            if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                if (string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn) || UcAgentVM.wAgentCodeIn.Trim() == "") {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.msgRptNeedAgentCd)));
                    return false;
                }
            }

            if (string.IsNullOrEmpty(PersonRelationshipResultData.wPersonCName) || PersonRelationshipResultData.wPersonCName.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.mPersonRelationship, " " + Lang.wPersonRID)));
                return false;
            } else if (string.IsNullOrEmpty(cmbRelatedClientNameText) || cmbRelatedClientNameText.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.mPersonRelationship, " " + Lang.wRelatedClientName)));
                return false;
            } else if (string.IsNullOrEmpty(PersonRelationshipResultData.wRelationType) || PersonRelationshipResultData.wRelationType.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.mPersonRelationship, " " + Lang.wRelationship)));
                return false;
            }

            SetRelationShips();

            if (string.IsNullOrEmpty(PersonRelationshipResultData.wRelatedPersonCName) || PersonRelationshipResultData.wRelatedPersonCName.Trim() == "" || PersonRelationshipResultData.wRelatedPersonCName.Trim() != cmbRelatedClientNameText) {
                ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.global_msgEmptyCustomer)));
                return false;
            }
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            try {
                ParamIn.bData = PersonRelationshipResultData;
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

        #region private Function
        private bool CompareRelationShipDtl() {
            if (PersonRelationshipResultData.wPersonCName != _oldPersonRelationshipResult.wPersonCName)
                return true;
            else if (PersonRelationshipResultData.wRelatePersonRid != _oldPersonRelationshipResult.wRelatePersonRid)
                return true;
            else if (PersonRelationshipResultData.wRelationType != _oldPersonRelationshipResult.wRelationType)
                return true;
            else if (PersonRelationshipResultData.wRemark != _oldPersonRelationshipResult.wRemark)
                return true;

            return false;
        }
        private void LoadRelationShipData() {
            IsBusy = true;
            try {
                RelationShips = Helper.Utils.GetLookupList("RELATIONSHIP");
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private async void LoadPersonAuthByAgentCodeIn() {
            if (!string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn)) {
                GetPersonAuthByAgentCodeInRt _rt = new GetPersonAuthByAgentCodeInRt() {
                    pAgentCodeIn = __UcAgentVM.wAgentCodeIn,
                    pCName = "",
                    bPageSize = 999,
                    bPageNum = 1,
                    bIp = LoginInfo.wCurrentIp
                };

                GetPersonAuthByAgentCodeInRp _u = await _repository.GetPersonAuthByAgentCodeInAsync(_rt);
                _personRelationShipsPersons = new List<GetPersonAuthByAgentCodeInResult>();
                if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                    PersonRelationshipByAgentCodeInLstData = new ObservableCollection<GetPersonAuthByAgentCodeInResult>(_u.wLst);
                    foreach (GetPersonAuthByAgentCodeInResult result in _u.wLst) {
                        _personRelationShipsPersons.Add(new GetPersonAuthByAgentCodeInResult { wSeqNo = result.wSeqNo, RowID = result.RowID, wRefRID = result.wRefRID, wCName = result.wCName });
                    }
                    _personRelationShipsPersons.Remove(_personRelationShipsPersons.Where(p => p.RowID == PersonRelationshipResultData.wPersonRid).FirstOrDefault());
                }
                RelatedClientNameList = _personRelationShipsPersons;
            } else {
                if (RelatedClientNameList != null) {
                    RelatedClientNameList.Clear();
                }

                if (PersonRelationshipByAgentCodeInLstData != null) {
                    PersonRelationshipByAgentCodeInLstData.Clear();
                }
            }
        }

        private void SetRelationShips() {
            if (PersonRelationshipResultData == null) {
                PersonRelationshipResultData = new GetPersonRelationshipResult();
            }

            if (string.IsNullOrEmpty(PersonRelationshipResultData.wRelationType)) {
                PersonRelationshipResultData.wRelationType = "";
            }
            if (string.IsNullOrEmpty(PersonRelationshipResultData.wRemark)) {
                PersonRelationshipResultData.wRemark = "";
            }
            if (PersonRelationshipResultData.wSeqNo == null) {
                PersonRelationshipResultData.wSeqNo = 0;
            }

            if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                if ((RelatedClientNameList != null && RelatedClientNameList.Any(s => s.wCName == cmbRelatedClientNameText) && (PersonRelationshipResultData.wRelatedPersonCName != cmbRelatedClientNameText))) {
                    PersonRelationshipResultData.wRelatedPersonCName = RelatedClientNameList.Where(s => s.wCName == cmbRelatedClientNameText).First().wCName;
                }
            }

            if (RelationShips != null && RelationShips.Count > 0 && (!string.IsNullOrEmpty(PersonRelationshipResultData.wRelationType))) {
                if (RelationShips.Where(objRelation => objRelation.Key.ToLower().Equals(PersonRelationshipResultData.wRelationType.ToLower())).FirstOrDefault() != null) {
                    PersonRelationshipResultData.wRelationTypeName = RelationShips.Where(objRelation => objRelation.Key.ToLower().Equals(PersonRelationshipResultData.wRelationType.ToLower())).FirstOrDefault().Title;
                }
            }
            if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                if (PersonRelationshipResultData.wRelatePersonRid == -1) {
                    PersonRelationshipResultData.wRefRID = PersonRelationshipResultData.wRefRID;
                } else {
                    PersonRelationshipResultData.wRefRID = -1;
                }
                PersonRelationshipResultData.RowID = -1;
            }

            PersonRelationshipResultData.wCrtBy = base.UpdateUserRid ?? 0;
            PersonRelationshipResultData.wCrtDt = DateTime.Now;
            PersonRelationshipResultData.wUpdBy = base.UpdateUserRid ?? 0;
            PersonRelationshipResultData.wUpdDt = DateTime.Now;
            PersonRelationshipResultData.wAgentCodeIn = UcAgentVM.wAgentCodeIn;
            PersonRelationshipResultData.wStatus = 'A';


        }

        private void UcAgentVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            if (e.PropertyName == "wAgentCodeIn") {
                LoadPersonAuthByAgentCodeIn();
            }
        }
        #endregion

    }

}
