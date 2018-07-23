using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Base.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Base.ViewModel.UserControls {
    public class UcDepartmentViewModel : ViewModelBase, IShortItemList {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcDepartmentViewModel>(TypeKey);
        }

        private BaseRepository __repository;
        public UcDepartmentViewModel() {
            if (__repository == null) {
                __repository = new BaseRepository();
            }
        }

        #region getters and setters
        private string __txtDepartmentText = Lang.wDepartment;
        public string txtDepartmentText { get { return __txtDepartmentText; } set { Set(() => txtDepartmentText, ref __txtDepartmentText, value); } }

        private string __txtTeamText = Lang.global_txtTeam;
        public string txtTeamText { get { return __txtTeamText; } set { Set(() => txtTeamText, ref __txtTeamText, value); } }

        private string __txtTeamMemberText = Lang.global_txtTeamMember;
        public string txtTeamMemberText { get { return __txtTeamMemberText; } set { Set(() => txtTeamMemberText, ref __txtTeamMemberText, value); } }


        private bool __isShowDepartment = true;
        public bool IsShowDepartment {
            get { return __isShowDepartment; }
            set {
                Set(() => IsShowDepartment, ref __isShowDepartment, value);
                if (!value) {
                    SelectedDepartment = null;
                }
            }
        }

        private bool __isShowDepartmentLabel = true;
        public bool IsShowDepartmentLabel {
            get { return __isShowDepartmentLabel; }
            set {
                Set(() => IsShowDepartmentLabel, ref __isShowDepartmentLabel, value);

            }
        }

        private bool __isShowTeam = true;
        public bool IsShowTeam {
            get { return __isShowTeam; }
            set {
                Set(() => IsShowTeam, ref __isShowTeam, value);
            }
        }

        private bool __isShowTeamLabel = true;
        public bool IsShowTeamLabel {
            get { return __isShowTeamLabel; }
            set {
                Set(() => IsShowTeamLabel, ref __isShowTeamLabel, value);
            }
        }

        private bool __isShowTeamMember = true;
        public bool IsShowTeamMember {
            get { return __isShowTeamMember; }
            set {
                Set(() => IsShowTeamMember, ref __isShowTeamMember, value);
            }
        }

        private bool __isShowTeamMemberLabel = true;
        public bool IsShowTeamMemberLabel {
            get { return __isShowTeamMemberLabel; }
            set {
                Set(() => IsShowTeamMemberLabel, ref __isShowTeamMemberLabel, value);
            }
        }

        private bool __isShowAllDepartment = true;
        public bool IsShowAllDepartment {
            get { return __isShowAllDepartment; }
            set {
                Set(() => IsShowAllDepartment, ref __isShowAllDepartment, value);
            }
        }

        private bool __isShowAllTeam = true;
        public bool IsShowAllTeam {
            get { return __isShowAllTeam; }
            set {
                Set(() => IsShowAllTeam, ref __isShowAllTeam, value);
            }
        }
        private bool __isShowAllTeamMember = true;

        public bool IsShowAllTeamMember {
            get { return __isShowAllTeamMember; }
            set {
                Set(() => IsShowAllTeamMember, ref __isShowAllTeamMember, value);
            }
        }

        private bool __isEnabled = true;

        public bool wIsEnabled {
            get { return __isEnabled; }
            set { Set(() => wIsEnabled, ref __isEnabled, value); }
        }

        public List<Option> DepartmentResult {
            get {
                if (IsShowAllDepartment) {
                    return Share.Global.OptionLst.DepartmentLst.OptionsAll;
                } else {
                    return Share.Global.OptionLst.DepartmentLst.Options;
                }
            }
        }

        private Option __selectedDepartment;
        public Option SelectedDepartment {
            get { return __selectedDepartment; }
            set {
                Set(() => SelectedDepartment, ref __selectedDepartment, value);
                if (IsShowTeam && __selectedDepartment != null) {
                    LoadTeamList();
                    //wTeamRid = 0;
                }
                if (IsShowTeamMember) {
                    if (__selectedTeam != null) {
                        LoadTeamMemberList();
                    } else {
                        TeamMemberResult = new List<GetTeamMemberList_BaseResult>();
                    }
                }
            }
        }

        private List<GetTeamList_BaseResult> __AllTeamResult = new List<GetTeamList_BaseResult>();
        public List<GetTeamList_BaseResult> AllTeamResult {
            get {
                return __AllTeamResult;
            }
            set {
                Set(() => AllTeamResult, ref __AllTeamResult, value);
            }
        }

        private List<GetTeamList_BaseResult> __TeamResult = new List<GetTeamList_BaseResult>();
        public List<GetTeamList_BaseResult> TeamResult {
            get {
                return __TeamResult;
            }
            set {
                Set(() => TeamResult, ref __TeamResult, value);
            }
        }

        private GetTeamList_BaseResult __selectedTeam;

        public GetTeamList_BaseResult SelectedTeam {
            get { return __selectedTeam; }
            set {
                Set(() => SelectedTeam, ref __selectedTeam, value);
                if (IsShowTeamMember && __selectedTeam != null) {
                    LoadTeamMemberList();
                    //wTeamMemberRid = 0;
                }
            }
        }

        private List<GetTeamMemberList_BaseResult> __AllTeamMemberResult = new List<GetTeamMemberList_BaseResult>();
        public List<GetTeamMemberList_BaseResult> AllTeamMemberResult {
            get {
                return __AllTeamMemberResult;
            }
            set {
                Set(() => AllTeamMemberResult, ref __AllTeamMemberResult, value);
            }
        }

        private List<GetTeamMemberList_BaseResult> __TeamMemberResult = new List<GetTeamMemberList_BaseResult>();
        public List<GetTeamMemberList_BaseResult> TeamMemberResult {
            get {
                return __TeamMemberResult;
            }
            set {
                Set(() => TeamMemberResult, ref __TeamMemberResult, value);
            }
        }

        private GetTeamMemberList_BaseResult __selectedTeamMember = new GetTeamMemberList_BaseResult();
        public GetTeamMemberList_BaseResult SelectedTeamMember {
            get { return __selectedTeamMember; }
            set {
                Set(() => SelectedTeamMember, ref __selectedTeamMember, value);
            }
        }

        private long __wDepartmentRid = 0;
        public long wDepartmentRid {
            get { return __wDepartmentRid; }
            set {
                Set(() => wDepartmentRid, ref __wDepartmentRid, value);
            }
        }

        private long __wTeamRid = 0;
        public long wTeamRid {
            get { return __wTeamRid; }
            set {
                Set(() => wTeamRid, ref __wTeamRid, value);
            }
        }

        private long __wTeamMemberRid = 0;
        public long wTeamMemberRid {
            get { return __wTeamMemberRid; }
            set {
                Set(() => wTeamMemberRid, ref __wTeamMemberRid, value);
            }
        }

        public string SelectedDeptName {
            get {
                if (SelectedDepartment != null) {
                    return SelectedDepartment.Title;
                } else {
                    return "";
                }
            }
        }

        public string SelectedTeamName {
            get {
                if (SelectedTeam != null) {
                    return SelectedTeam.wName;
                } else {
                    return "";
                }
            }
        }

        public string SelectedTeamMemberName {
            get {
                if (SelectedTeamMember != null) {
                    return SelectedTeamMember.wName;
                } else {
                    return "";
                }
            }
        }
        #endregion

        #region public function
        public override void Set_ViewModel() {
            __repository = new BaseRepository();

            //Set ViewModel Setting
            FunctionCd = ViewModelCode.UCDEPARTMENTVIEW;
            ModuleTitle = "Uc Department";

            LoadAllTeamList();
            LoadAllTeamMemberList();

            base.Set_ViewModel();
        }

        public List<ShortSearchPanelItemModel> ToShortItem() {
            List<ShortSearchPanelItemModel> _lst = new List<ShortSearchPanelItemModel>();
            if (IsShowDepartment) {
                if (SelectedDepartment != null) {
                    _lst.Add(new ShortSearchPanelItemModel() { ItemTitle = txtDepartmentText, ItemValue = SelectedDepartment.Title });
                }
            }
            if (IsShowTeam) {
                if (SelectedTeam != null) {
                    _lst.Add(new ShortSearchPanelItemModel() { ItemTitle = txtTeamText, ItemValue = SelectedTeam.wName });
                }
            }
            if (IsShowTeamMember) {
                if (SelectedTeamMember != null) {
                    _lst.Add(new ShortSearchPanelItemModel() { ItemTitle = txtTeamMemberText, ItemValue = SelectedTeamMember.wName });
                }
            }
            return _lst;
        }

        public void Reset() {

        }

        #endregion

        #region private function
        private void LoadAllTeamList() {
            try {
                // Reset combo box list
                AllTeamResult = new List<GetTeamList_BaseResult>();
                AllTeamResult.Add(new BaseService.GetTeamList_BaseResult { RowID = 0, wDeptRID = 0, wName = Lang.btnSelAll });

                GetTeamList_BaseRt _rt = new GetTeamList_BaseRt();
                _rt.pTeamName = "";
                _rt.pDeptRID = 0;
                _rt.pDeptCode = "";
                _rt.pLineGrp = LoginInfo.wLineGrp;
                _rt.pStatus = "A";

                GetTeamList_BaseRp _getTeamList_BaseRp = __repository.GetTeamList_Base(_rt);
                if (_getTeamList_BaseRp.msg == "OK") {
                    if (_getTeamList_BaseRp.wRecordCount > 0) {
                        AllTeamResult.AddRange(_getTeamList_BaseRp.wLst.ToList());
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _getTeamList_BaseRp.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }

        private void LoadAllTeamMemberList() {
            try {
                // Reset combo box list
                AllTeamMemberResult = new List<GetTeamMemberList_BaseResult>();
                AllTeamMemberResult.Add(new BaseService.GetTeamMemberList_BaseResult { RowID = 0, wTeamRID = 0, wUsrRID = 0, wCName = Lang.btnSelAll });

                GetTeamMemberList_BaseRt _rt = new GetTeamMemberList_BaseRt();
                _rt.pTeamRid = 0;

                GetTeamMemberList_BaseRp _getTeamMemberList_BaseRp = __repository.GetTeamMemberList_Base(_rt);
                if (_getTeamMemberList_BaseRp.msg == "OK") {
                    if (_getTeamMemberList_BaseRp.wRecordCount > 0) {
                        AllTeamMemberResult.AddRange(_getTeamMemberList_BaseRp.wLst.ToList());
                    } else {
                        AllTeamMemberResult = new List<GetTeamMemberList_BaseResult>();
                    }
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + ex.Message);
            }
        }

        private void LoadTeamList() {
            try {
                TeamResult = AllTeamResult.Where(w => w.wDeptRID == (SelectedDepartment.KeyID ?? 0) || (w.RowID == 0 && IsShowAllTeam)).ToList();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }

        private void LoadTeamMemberList() {
            try {
                TeamMemberResult = AllTeamMemberResult.Where(w => (w.wTeamRID == (SelectedTeam.RowID) || (w.wTeamRID == 0 && IsShowAllTeamMember)) &&
                (w.wStatus == "ACTIVE" || w.wUsrRID == wTeamMemberRid)).ToList();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + ex.Message);
            }
        }
        #endregion
    }
}
