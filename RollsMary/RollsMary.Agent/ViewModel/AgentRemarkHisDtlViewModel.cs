using GalaSoft.MvvmLight.Command;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.Model;
using RollsMary.Agent.Service;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Agent.ViewModel {
    /// <summary>
    /// 戶口資料 > 戶口備註管理 dtl
    /// </summary>
    public class AgentRemarkHisDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            if (UcAgentCdVM != null) {
                UcAgentCdVM.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<AgentRemarkHisDtlViewModel>(TypeKey);
        }

        private AgentRepository _repository = new AgentRepository();
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.AGENTREMARKHISDTL;
            ModuleTitle = Lang.txtAgentRemarkHisDtl;
            SetDtlTitleName(Lang.txtAgentRemarkHisDtl);
            base.Set_ViewModel();
        }

        public override void Preload() {
            UcAgentCdVM = new UcAgentViewModel(this.FunctionCd) { IncludeTerminate = "I" };
            //UcAgentCdVM.GetAgentCommand.Execute(null);

            LoadDeptLst();
            LoadData();
            RaisePropertyChanged("IsVisableAutoOp");
            base.Preload();
        }

        private GetAgentRemarkHis_ByRowIDResult _agentRemarkResult;
        public GetAgentRemarkHis_ByRowIDResult AgentRemarkResult {
            get { return _agentRemarkResult; }
            set { Set(() => AgentRemarkResult, ref _agentRemarkResult, value); }
        }

        private List<OptionItem> _deptMutilLst;
        public List<OptionItem> DeptMutilLst {
            get { return _deptMutilLst; }
            set { Set(() => DeptMutilLst, ref _deptMutilLst, value); }
        }

        private List<OptionItem> _RemarkMutilLst;
        public List<OptionItem> RemarkMutilLst {
            get {
                if (_RemarkMutilLst == null) {
                    _RemarkMutilLst = (from e in RemarkForFuncOptLst.Options
                                       select new OptionItem() {
                                           wIsSelected = false,
                                           wTitle = e.Title,
                                           wKey = e.Key
                                       }).ToList();

                }
                return _RemarkMutilLst;
            }
            set { Set(() => RemarkMutilLst, ref _RemarkMutilLst, value); }
        }

        public List<OptionItem> DeptSelectedLst = new List<OptionItem>();

        private List<OptionItem> _IsIncludeSubLevel;
        public List<OptionItem> IsIncludeSubLevel {
            get { return _IsIncludeSubLevel; }
            set { Set(() => IsIncludeSubLevel, ref _IsIncludeSubLevel, value); }
        }

        private bool _IsVisableAutoOp;
        public bool IsVisableAutoOp {
            get {
                if (ParamIn != null) {
                    //if (base.BaseIsTelB) {
                    //    _IsVisableAutoOp = false;
                    //} else {
                    _IsVisableAutoOp = ((Base.Model.EditAgentRemarkHisMessage)ParamIn).pActionType == 'I' ? true : false;
                    //}
                }
                return _IsVisableAutoOp;
            }
            set {
                Set(() => IsVisableAutoOp, ref _IsVisableAutoOp, value);
            }
        }

        private List<mLookupModel> _AutoOpLst;
        public List<mLookupModel> AutoOpLst {
            get {
                if (_AutoOpLst == null) {
                    _AutoOpLst = SysInfo.mLookup.Where(w => w.wType == "REMARK_AUTO_OP").OrderBy(o => o.wSeqNo).ToList();
                }
                return _AutoOpLst;
            }
        }

        private mLookupModel _AutoOp;
        public mLookupModel AutoOp {
            get { return _AutoOp; }
            set {
                Set(() => AutoOp, ref _AutoOp, value);

                //2018-10-19 OP#21811, 新增戶口備註內加入自動剔選功能
                mLookupModel _OpRemark = SysInfo.mLookup.Where(w => w.wType == "REMARK_AUTO_OP2" && w.wCode == value.wCode).FirstOrDefault();
                string[] _AutoDept = value.wDescr.Split(',');
                string[] _AutoRemark = (_OpRemark == null ? "" : _OpRemark.wDescr).Split(',');
                long _Importance = _OpRemark == null ? -1 : _OpRemark.wSeqNo;
                DeptMutilLst.ForEach(f => f.wIsSelected = (value.wDescr.ToUpper() == "ALL" || _AutoDept.Contains(f.wKey)) ? true : false);
                DeptSelectedLst.Clear();
                DeptSelectedLst.AddRange(DeptMutilLst.Where(w => w.wIsSelected));
                RemarkMutilLst.ForEach(f => f.wIsSelected = (_AutoRemark[0].ToUpper() == "ALL" || _AutoRemark.Contains(f.wKey)) ? true : false);
                if (_Importance > 0) {
                    if (ImportanceLst.Options.Where(w => w.Key == _Importance.ToString()).Count() > 0) {
                        AgentRemarkResult.wImportance = (short)_Importance;
                    }
                }

            }
        }


        #region Commands

        private RelayCommand<string> _AddDayCommand = null;

        public RelayCommand<string> AddDayCommand {
            get {
                if (_AddDayCommand == null) {
                    _AddDayCommand = new RelayCommand<string>(
                       (days) => this.OnAddDayCommand(days),
                      (days) => true);
                }
                return _AddDayCommand;
            }
        }

        private RelayCommand<string> _AddMonthCommand = null;

        public RelayCommand<string> AddMonthCommand {
            get {
                if (_AddMonthCommand == null) {
                    _AddMonthCommand = new RelayCommand<string>(
                       (m) => this.OnAddMonthCommand(m),
                      (m) => true);
                }
                return _AddMonthCommand;
            }
        }

        private RelayCommand _DateNeverCommand = null;

        public RelayCommand DateNeverCommand {
            get {
                if (_DateNeverCommand == null) {
                    _DateNeverCommand = new RelayCommand(
                       () => this.OnDateNeverCommand(),
                      () => true);
                }
                return _DateNeverCommand;
            }
        }

        private ICommand _deptCheckedCommand;
        public ICommand DeptCheckedCommand {
            get {
                if (_deptCheckedCommand == null) {
                    _deptCheckedCommand = new RelayCommand<OptionItem>(OnDeptCheckedCommand);
                }
                return _deptCheckedCommand;
            }
        }

        private ICommand _selectAllCommand;
        public ICommand SelectAllCommand {
            get {
                if (_selectAllCommand == null) {
                    _selectAllCommand = new RelayCommand<string>(OnSelectAllCommand);
                }
                return _selectAllCommand;
            }
        }

        private ICommand _unSelectAllCommand;
        public ICommand UnSelectAllCommand {
            get {
                if (_unSelectAllCommand == null) {
                    _unSelectAllCommand = new RelayCommand<string>(OnUnSelectAllCommand);
                }
                return _unSelectAllCommand;
            }
        }

        #endregion

        /// <summary>
        /// type:P,R ,P是部门，R是备注
        /// </summary>
        private void OnSelectAllCommand(string type) {
            switch (type) {
                case "P":
                    if (DeptMutilLst.Any()) {
                        DeptSelectedLst.Clear();
                        foreach (var _item in DeptMutilLst) {
                            _item.wIsSelected = true;
                            DeptSelectedLst.Add(_item);
                        }
                    }
                    break;
                case "R":
                    if (RemarkMutilLst != null) {
                        RemarkMutilLst.ForEach(e => e.wIsSelected = true);
                    }
                    break;
            }

        }

        /// <summary>
        /// type:P,R ,P是部门，R是备注
        /// </summary>
        private void OnUnSelectAllCommand(string type) {
            switch (type) {
                case "P":
                    if (DeptMutilLst.Any()) {
                        DeptSelectedLst.Clear();
                        foreach (var _item in DeptMutilLst) {
                            _item.wIsSelected = false;
                        }
                    }
                    break;
                case "R":
                    if (RemarkMutilLst != null) {
                        RemarkMutilLst.ForEach(e => e.wIsSelected = false);
                    }
                    break;
            }
        }

        private void OnDeptCheckedCommand(OptionItem item) {
            if (item == null) return;
            var _find = DeptSelectedLst.FirstOrDefault(q => q.wKey == item.wKey);
            if (_find != null) {
                DeptSelectedLst.Remove(_find);
            }

            if (item.wIsSelected) {
                var _entity = new OptionItem() {
                    wKey = item.wKey,
                    wIsSelected = item.wIsSelected,
                    wTitle = item.wTitle
                };

                DeptSelectedLst.Add(_entity);
            }
        }

        private void OnDateNeverCommand() {
            AgentRemarkResult.wExpireDatetime = null;
        }
        private void OnAddMonthCommand(string months) {
            AgentRemarkResult.wExpireDatetime = (AgentRemarkResult.wExpireDatetime ?? DateTime.UtcNow.AddHours(8)).AddMonths(Convert.ToInt32(months));
        }
        private void OnAddDayCommand(string days) {
            if (days == "-1") {
                AgentRemarkResult.wExpireDatetime = DateTime.UtcNow.AddHours(8);
            } else {
                AgentRemarkResult.wExpireDatetime = (AgentRemarkResult.wExpireDatetime ?? DateTime.UtcNow.AddHours(8)).AddDays(Convert.ToInt32(days));
            }
        }

        //Command Function
        public override bool Before_SaveCommand() {
            AgentRemarkResult.wAgentCodeIn = UcAgentCdVM.wAgentCodeIn;
            // Do Checking in Before Command, it will run before all action code checking
            if (!DeptMutilLst.Any() || DeptSelectedLst == null || DeptSelectedLst.Count() == 0 || string.IsNullOrEmpty(AgentRemarkResult.wAgentCodeIn) || string.IsNullOrEmpty(AgentRemarkResult.wRemark) || AgentRemarkResult.wImportance <= 0) {
                ShowMessage(DialogType.Caution, Lang.global_msgMissData);
                return false;
            }

            return base.Before_SaveCommand();
        }
        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        #region Function


        private async void LoadData() {
            var param = ((Base.Model.EditAgentRemarkHisMessage)ParamIn);
            //if (base.BaseIsTelB) {
            //    OnSelectAllCommand("P");
            //}
            if (param.pActionType == 'U' || param.bActionType == ActionType.EDIT) {
                UcAgentCdVM.wIsEnabled = false;
                GetAgentRemark_ByRowIDRp _c = await _repository.GetAgentRemark_ByRowId((param == null) ? -1 : param.RowId);
                if (_c.msg == "OK") {
                    AgentRemarkResult = _c.wLst;
                    //AgentRemarkResult.wLocationStr 修改為 AgentRemarkResult.wLocation
                    /*wLocationStr =
                      SELECT      ',' + lu.wTitle
            FROM      (SELECT wCode, wTitle FROM mLookUp WHERE wType='DEPT' and wUserLineGrp = arh.wUserLineGrp) AS lu
            WHERE      ',' + arh.wLocation + ',' LIKE '%,' + lu.wCode + ',%'
            FOR XML PATH('')), 1, 1, '')
                     * */
                    if (string.IsNullOrEmpty(AgentRemarkResult.wLocation)) {
                        OnSelectAllCommand("P");
                    } else {
                        if (DeptMutilLst.Any()) {
                            DeptSelectedLst.Clear();
                            foreach (var _item in DeptMutilLst) {
                                if (AgentRemarkResult.wLocation.IndexOf(_item.wKey) >= 0) {
                                    _item.wIsSelected = true;
                                    DeptSelectedLst.Add(_item);
                                }

                            }
                        }
                    }
                    if (RemarkMutilLst.Any()) {
                        RemarkMutilLst.Where(q => (AgentRemarkResult.wForFunction ?? string.Empty).Split(',').Contains(q.wKey)).ToList().ForEach(e => e.wIsSelected = true);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\r\n" + _c.msg);
                }
            } else {
                AgentRemarkResult = new GetAgentRemarkHis_ByRowIDResult() {
                    wCompNo = LoginInfo.wCompNo,
                    wCrtDept = LoginInfo.wDept,
                    wCageCodeIn = LoginInfo.wCageCodeIn,
                    wCurDateTime = DateTime.Now,
                    wCrtBy = LoginInfo.wUserRid ?? 0,
                    wType = "REMARK",
                    wAgentCodeIn = param.AgentCodeIn,//not empty from agentdtl
                    wRemark = "",
                    wImportance = 0,
                    wLocation = "",
                    wUserLineGrp = LoginInfo.wLineGrp,
                    wExpireDatetime = null,
                    wIsIncludeSubLevel = 'N'
                };
            }

            UcAgentCdVM.wAgentCodeIn = AgentRemarkResult.wAgentCodeIn;
            if (!String.IsNullOrWhiteSpace(UcAgentCdVM.wAgentCodeIn)) {
                UcAgentCdVM.GetAgentCommand.Execute(null);
            }
        }
        private async void SaveData() {
            //AgentRemarkResult.wAgentCodeIn = UcAgentCdVM.wAgentCodeIn;
            var param = (Base.Model.EditAgentRemarkHisMessage)ParamIn;
            AgentRemarkResult.wUpdBy = base.UpdateUserRid ?? 0;
            AgentRemarkResult.wUpdDt = Utils.Now;
            if (param.pActionType == 'I') {
                AgentRemarkResult.wCurDateTime = Utils.Now;
                AgentRemarkResult.wCrtBy = base.UpdateUserRid ?? 0;
            } else if (param.pActionType == 'U') {
            }

            if (DeptMutilLst.Count() == DeptSelectedLst.Count()) {
                AgentRemarkResult.wLocation = "";
            } else {
                AgentRemarkResult.wLocation = "";
                foreach (var _item in DeptSelectedLst) {
                    AgentRemarkResult.wLocation += _item.wKey.ToString() + ",";
                }
                AgentRemarkResult.wLocation = AgentRemarkResult.wLocation.Substring(0,
                    AgentRemarkResult.wLocation.Length - 1);
            }

            AgentRemarkResult.wForFunction = string.Join(",", RemarkMutilLst.Where(q => q.wIsSelected).Select(q => q.wKey));

            SetBaseRp _rtn = await _repository.SetAgentRemark(new List<GetAgentRemarkHis_ByRowIDResult>() { AgentRemarkResult }, param.pActionType);
            if (_rtn.msg == "OK") {
                AgentRemarkResult.RowID = _rtn.ReturnRowID;
                param.pActionType = 'U';
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                Run_CloseCommand(PopupResultType.Success);
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rtn.msg);
            }
        }

        private void LoadDeptLst() {
            if (DeptMutilLst == null) {
                DeptMutilLst = new List<OptionItem>();
            }
            DeptMutilLst.Clear();
            DeptMutilLst = (from q in RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForAgentRemark
                            select new OptionItem() {
                                wKey = q.Key,
                                wTitle = q.Title,
                                wIsSelected = false
                            }).ToList();
        }

        #endregion


        private UcAgentViewModel __ucAgentCdVM;
        public UcAgentViewModel UcAgentCdVM {
            get { return __ucAgentCdVM; }
            set { Set(() => UcAgentCdVM, ref __ucAgentCdVM, value); }
        }
    }
}
