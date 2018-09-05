using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Base.ViewModel.UserControls {
    public class UcStaffViewModel : ViewModelBase, IShortItem {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcStaffViewModel>(TypeKey);
        }

        public Service.BaseRepository __repository = new Service.BaseRepository();


        private string __ParentFunctionCd;
        public UcStaffViewModel() {

        }
        public UcStaffViewModel(string pParentFunctionCd) {
            __ParentFunctionCd = pParentFunctionCd;

        }
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.UCSTAFF;
            ModuleTitle = "Uc Staff";

            base.Set_ViewModel();
        }


        private string _wUsrRid;
        public string wUsrRid {
            get { return _wUsrRid; }
            set {
                Set(() => wUsrRid, ref _wUsrRid, value);
            }
        }

        private long _RowId;
        public long wRowId {
            get { return _RowId; }
            set {
                Set(() => wRowId, ref _RowId, value);
            }
        }

        private long? _wTeamRid;
        public long? wTeamRid {
            get { return _wTeamRid; }
            set {
                Set(() => wTeamRid, ref _wTeamRid, value);
            }
        }

        private string _wTeamName;
        public string wTeamName {
            get { return _wTeamName; }
            set {
                Set(() => wTeamName, ref _wTeamName, value);
            }
        }

        private string _wDepositor;
        public string wDepositor {
            get { return _wDepositor; }
            set {
                Set(() => wDepositor, ref _wDepositor, value);
            }
        }

        private bool _isEnabled = true;
        public bool wIsEnabled {
            get { return _isEnabled; }
            set { Set(() => wIsEnabled, ref _isEnabled, value); }
        }

        private Visibility _isVisCName = Visibility.Visible;
        public Visibility isVisCName {
            get { return _isVisCName; }
            set { Set(() => isVisCName, ref _isVisCName, value); }
        }

        private Visibility _VisStaffTextV2 = Visibility.Visible;
        public Visibility VisStaffTextV2 {
            get { return _VisStaffTextV2; }
            set { Set(() => VisStaffTextV2, ref _VisStaffTextV2, value); }
        }

        private Visibility _isVisCNameV2 = Visibility.Visible;
        public Visibility isVisCNameV2 {
            get { return _isVisCNameV2; }
            set { Set(() => isVisCNameV2, ref _isVisCNameV2, value); }
        }



        private GetUsrResult _UsrData;

        public GetUsrResult UsrData {
            get { return _UsrData; }
            set {
                Set(() => UsrData, ref _UsrData, value);
                SetStaff();
                RaisePropertyChanged("");
            }
        }

        public bool IsLoadingUsrInfo = false;

        private ICommand _getStaffCommand;
        public ICommand GetStaffCommand {
            get {
                //if (_getStaffCommand == null) {
                _getStaffCommand = new RelayCommand<string>((param) => OnGetStaffCommand(param));
                //}
                return _getStaffCommand;
            }
        }

        public void OnGetStaffCommand(string pInputUsrRid) {


            /*
			 pInputUsrRid = null          mean LostFocus
			 pInputUsrRid have value      mean Enter
			 */
            wUsrRid = pInputUsrRid ?? wUsrRid;

            if (!string.IsNullOrEmpty(wUsrRid)) {
                if (wUsrRid != (UsrData == null ? "" : UsrData.wUsrId)) {
                    GetStaffInfo();
                    MoveNext();
                    //  VisStaffTextV2 = Visibility.Visible;
                    //   isVisCNameV2 = Visibility.Visible;
                }
            } else {
                UsrData = null;
            }
        }

        public void GetStaffInfo() {
            if (string.IsNullOrEmpty(wUsrRid)) {
                UsrData = null;
            } else {
                IsLoadingUsrInfo = true;
                GetUserRt _rt = new GetUserRt() {
                    pUsrID = wUsrRid,
                    pLineGrp = string.Empty

                };
                GetUserRp _rtn = __repository.GetUser_Base(_rt);
                if (_rtn.wLst != null) {
                    UsrData = _rtn.wLst.FirstOrDefault();
                } else {
                    UsrData = null;
                }
                IsLoadingUsrInfo = false;
            }
        }

        public void Reset() {
            UsrData = null;
            wUsrRid = string.Empty;
            wDepositor = string.Empty;
            wTeamRid = null;
            wTeamName = string.Empty;

        }


        private void SetStaff() {

            if (UsrData == null) {
                wUsrRid =
                wDepositor =
                null;
                wRowId = 0;

                wTeamRid = null;
                wTeamName = string.Empty;

            } else {
                wUsrRid = UsrData.wUsrId;
                wDepositor = UsrData.wCName;
                wRowId = UsrData.RowID;

                wTeamRid = UsrData.wTeamRid;
                wTeamName = UsrData.wTeamName;


            }


            RaisePropertyChanged(typeof(UcStaffViewModel).Name);


        }

        public ShortSearchPanelItemModel ToShortItem() {
            ShortSearchPanelItemModel _item = new ShortSearchPanelItemModel() {
                ItemTitle = Lang.txtStaffNo, ItemValue = wDepositor,
                ItemKey = wUsrRid, IsAgentItem = false
            };

            return _item;
        }
    }
}
