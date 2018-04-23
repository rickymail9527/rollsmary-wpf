using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Master.MasterService;
using RollsMary.Master.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows.Input;

namespace RollsMary.Master.ViewModel {
    /// <summary>
    /// CRM > 基本管理 > 員工組別管理
    /// </summary>
    public class TeamMemberByUsrDtlViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<TeamMemberByUsrDtlViewModel>(TypeKey);
        }

        #region private properties
        private IMasterRepository _repository;
        #endregion private properties


        public TeamMemberByUsrDtlViewModel(IMasterRepository pRepository) {
            _repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.TEAMMEMBERBYUSRDTL;
            ModuleTitle = "TEAMMEMBERBYUSRDTL";
            TitleName = Lang.typeTEAMMEMBERBYUSRDTL_Core;
            base.Set_ViewModel();
        }

        private DataList<GetTeamLst_ByUsrResult> __InTeamLstData;
        public DataList<GetTeamLst_ByUsrResult> InTeamLstData {
            get { return __InTeamLstData; }
            set {
                Set(() => InTeamLstData, ref __InTeamLstData, value);
            }
        }

        private ObservableCollection<GetTeamLst_ByUsrResult> __NonInTeamLstData;
        public ObservableCollection<GetTeamLst_ByUsrResult> NonInTeamLstData {
            get { return __NonInTeamLstData; }
            set {
                Set(() => NonInTeamLstData, ref __NonInTeamLstData, value);
            }
        }

        private List<GetTeamLst_ByUsrResult> __FullTeamLstData;
        public List<GetTeamLst_ByUsrResult> FullTeamLstData {
            get { return __FullTeamLstData; }
            set {
                Set(() => FullTeamLstData, ref __FullTeamLstData, value);
            }
        }

        //private GetTeamMemberLst_ByUsrResult __User;
        //public GetTeamMemberLst_ByUsrResult User {
        //    get { return __User; }
        //    set {
        //        Set(() => User, ref __User, value);
        //    }
        //}

        private string _wRole;
        public string wRole {
            get { return _wRole; }
            set {
                Set(() => wRole, ref _wRole, value);
            }
        }


        private long _wDeptRID;
        public long wDeptRID {
            get { return _wDeptRID; }
            set {
                Set(() => wDeptRID, ref _wDeptRID, value);
            }
        }

        private UcStaffViewModel _UcStaffVM;
        public UcStaffViewModel UcStaffVM {
            get {
                if (_UcStaffVM == null) {
                    _UcStaffVM = new UcStaffViewModel();
                    _UcStaffVM.PropertyChanged += _UcStaffVM_PropertyChanged;
                }
                return _UcStaffVM;
            }
            set {
                Set(() => UcStaffVM, ref _UcStaffVM, value);
            }
        }

        public override void Preload() {
            //Initialize the collection            
            InTeamLstData = new DataList<GetTeamLst_ByUsrResult>();
            NonInTeamLstData = new ObservableCollection<GetTeamLst_ByUsrResult>();

            GetTeamMemberLst_ByUsrResult _user = ParamIn.bData as GetTeamMemberLst_ByUsrResult;
            UcStaffVM.wUsrRid = _user.wUsrId ?? "";
            UcStaffVM.GetStaffInfo();

            //OnUserChanged();

            base.Preload();
        }

        public override bool Before_SaveCommand() {

            return base.Before_SaveCommand();
        }


        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        private async void SaveData(bool isPrint = false) {
            IsBusy = true;
            try {
                InTeamLstData.ToList().ForEach(f => { f.wRole = wRole; f.wUsrRID = UcStaffVM.UsrData.RowID; });
                var _tmpLst = InTeamLstData.GetChange();
                SetTeamMember_ByUsrRp _u = await _repository.SetTeamMember_ByUsrAsync(new SetTeamMember_ByUsrRt {
                    pUsrRID = UcStaffVM.UsrData.RowID,
                    pLst = _tmpLst.ToArray(),
                    bMainCompNo = LoginInfo.wCompMainNo
                });

                if (_u.ErrCode == 0) {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    base.Run_CloseCommand();
                } else {
                    ShowMessage(DialogType.Error, string.Format("{0}\r\n{1}", Lang.global_msgFail, _u.msg));
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        public override void Run_DelCommand() {
            base.Run_DelCommand();
        }


        #region Load Data
        private async void LoadFullTeamList() {
            IsBusy = true;
            try {
                GetTeamLst_ByUsrRp _u = await _repository.GetTeamLst_ByUsrAsync(new GetTeamLst_ByUsrRt {
                    pUsrRID = UcStaffVM.UsrData.RowID,
                    pDeptRID = 0,
                    pInTeam = ' '
                });

                if (_u.msg.Equals("OK")) {
                    FullTeamLstData = _u.wLst.ToList();

                    InTeamLstData = new DataList<GetTeamLst_ByUsrResult>(FullTeamLstData.Where(m => m.wInTeam == "Y"));
                    NonInTeamLstData = new ObservableCollection<GetTeamLst_ByUsrResult>(FullTeamLstData.Where(m => m.wInTeam == "N" && m.wDeptRID == wDeptRID));

                    wRole = InTeamLstData.Select(s => s.wRole).FirstOrDefault() ?? "MEMBER";
                } else {
                    FullTeamLstData = new List<GetTeamLst_ByUsrResult>();

                    InTeamLstData = new DataList<GetTeamLst_ByUsrResult>();
                    NonInTeamLstData = new ObservableCollection<GetTeamLst_ByUsrResult>();

                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        #endregion

        #region Grid Command

        private ICommand _RemoveTeamCommand;
        public ICommand RemoveTeamCommand {
            get {
                if (_RemoveTeamCommand == null) {
                    _RemoveTeamCommand = new RelayCommand<GetTeamLst_ByUsrResult>((param) => RemoveTeam(param));
                }
                return _RemoveTeamCommand;
            }
        }
        private ICommand _AddTeamCommand;
        public ICommand AddTeamCommand {
            get {
                if (_AddTeamCommand == null) {
                    _AddTeamCommand = new RelayCommand<GetTeamLst_ByUsrResult>((param) => AddTeam(param));
                }
                return _AddTeamCommand;
            }
        }

        private void RemoveTeam(GetTeamLst_ByUsrResult pRecord) {
            try {
                pRecord.wInTeam = "N";
                InTeamLstData.Remove(pRecord);

                NonInTeamLstData.Add(pRecord);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }
        }

        private void AddTeam(GetTeamLst_ByUsrResult pRecord) {
            try {
                NonInTeamLstData.Remove(pRecord);

                pRecord.wInTeam = "Y";
                InTeamLstData.Add(pRecord);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }
        }

        private void _UcStaffVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "UsrData":
                    OnUserChanged();
                    break;
            }
        }

        private void OnUserChanged() {
            Task.Run(() => {
                wDeptRID = DepartmentLst.Options.Where(m => m.Key == UcStaffVM.UsrData.wDept).Select(s => s.KeyID).FirstOrDefault() ?? 0;
                LoadFullTeamList();
            });

        }

        #endregion

    }
}
