using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Core.CoreService;
using RollsMary.Core.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;

namespace RollsMary.Core.ViewModel.UserControls {

    /// <summary>
    /// This class contains properties that a View can data bind to.
    /// <para>
    /// See http://www.galasoft.ch/mvvm
    /// </para>
    /// </summary>
    public class MenuViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<MenuViewModel>(TypeKey);
        }

        #region private properties

        private CoreRepository __repository = new CoreRepository();
        private bool __isActive;
        private bool __isBusy;
        private bool __isSelected;
        private bool __wIsOffline = false;
        private ObservableCollection<GetRoleFunctionListResult> __functionList;
        private ObservableCollection<GetRoleFunctionList_OfflineResult> __functionList_Offline;

        #endregion private properties

        //Constructor
        /// <summary>
        /// Initializes a new instance of the MenuViewModel class.
        /// </summary>
        public MenuViewModel() {
            ResetData();
            LoadData();
        }

        #region commands

        private RelayCommand<object> __clickCommand;

        public RelayCommand<object> ClickCommand {
            get {
                return __clickCommand ??
                       (__clickCommand =
                           new RelayCommand<object>(OnClickCommand, item => !IsBusy)
                       );
            }
        }

        #endregion commands

        #region getters and setters

        public ObservableCollection<GetRoleFunctionListResult> MenuItems {
            get { return __functionList; }
            private set {
                Set(() => MenuItems, ref __functionList, value);
            }
        }
        public ObservableCollection<GetRoleFunctionList_OfflineResult> MenuItems_Offline {
            get { return __functionList_Offline; }
            private set {
                Set(() => MenuItems_Offline, ref __functionList_Offline, value);
            }
        }

        public bool IsSelected {
            get { return __isSelected; }
            set {
                Set(() => IsSelected, ref __isSelected, value);
            }
        }

        public bool IsActive {
            get { return __isActive; }
            set {
                Set(() => IsActive, ref __isActive, value);
            }
        }

        public bool IsBusy {
            get { return __isBusy; }
            set {
                Set(() => IsBusy, ref __isBusy, value);
            }
        }

        public bool wIsOffline {
            get { return __wIsOffline; }
            set {
                Set(() => wIsOffline, ref __wIsOffline, value);
            }
        }


        #endregion getters and setters

        #region private functions

        private void ResetData() {
            __isActive = false;
            __isBusy = false;
            __functionList = new ObservableCollection<GetRoleFunctionListResult>();
            __functionList_Offline = new ObservableCollection<GetRoleFunctionList_OfflineResult>();
        }

        private async void LoadData() {
            //##test will change after-event of login

            //List<RollsMary.Share.Models.RoleFunction> _convertList = new List<Share.Models.RoleFunction>();

            //_rp.wLst.ToList().ForEach(e => _convertList.Add(e.CastWithPropertyNames<RollsMary.Share.Models.RoleFunction>()));
            //Share.Global.LoginInfo.RoleFunctionList = _convertList;
            //Share.Global.LoginInfo.wLineGrp = "";
            //Share.Global.LoginInfo.wCompNo = 10;
            //Share.Global.LoginInfo.wCompMainNo = 10;
            //_rtn.Add(new GetRoleFunctionListResult() { wFunctionCd = "ROOT"});

            wIsOffline = Share.Global.LoginInfo.wIsOffline;
            //wIsOffline = true;
            if (wIsOffline) {

                GetRoleFunctionList_OfflineRp _rp_Offline = await __repository.GetRoleFunctionList_OfflineAsync(Share.Global.LoginInfo.wUserId);

                List<GetRoleFunctionList_OfflineResult> _rtn = _rp_Offline.wLst.Where(w => w.wActionType == RoleFunctionActionType.MENU.ToString()).ToList();

                _rp_Offline.wLst = _rtn.ToArray();

                foreach (var _item in _rp_Offline.wLst) {
                    _item.Title = Share.Utils.GetLangByKey("type" + _item.wFunctionCd + "_Core");
                }

                MenuItems_Offline = new ObservableCollection<GetRoleFunctionList_OfflineResult>(FormatMenuItem_Offline(_rp_Offline.wLst, "ROOT"));
            } else {

                GetRoleFunctionListRp _rp = await __repository.GetRoleFunctionListAsync(Share.Global.LoginInfo.wUserId);

                List<GetRoleFunctionListResult> _rtn = _rp.wLst.Where(w => w.wActionType == RoleFunctionActionType.MENU.ToString()).ToList();

                _rp.wLst = _rtn.ToArray();

                foreach (var _item in _rp.wLst) {
                    _item.Title = Share.Utils.GetLangByKey("type" + _item.wFunctionCd + "_Core");
                }

                MenuItems = new ObservableCollection<GetRoleFunctionListResult>(FormatMenuItem(_rp.wLst, "ROOT"));
            }
        }

        private ObservableCollection<GetRoleFunctionListResult> FormatMenuItem(IEnumerable<GetRoleFunctionListResult> items, string parentCd) {
            var _items = items as IList<GetRoleFunctionListResult> ?? items.ToList();

            var _response = new ObservableCollection<GetRoleFunctionListResult>(_items.ToList().Where(q => q.wParentCd == parentCd).OrderBy(q => q.wSort));
            if (_response.Any()) {
                foreach (var _item in _response) {
                    var _i = _item;
                    _item.Children = FormatMenuItem(_items, _i.wFunctionCd);
                    _item.ParentItem = _items.ToList().FirstOrDefault(q => q.wFunctionCd == parentCd);
                }
            }
            return _response;
        }

        private ObservableCollection<GetRoleFunctionList_OfflineResult> FormatMenuItem_Offline(IEnumerable<GetRoleFunctionList_OfflineResult> items, string parentCd) {
            var _items = items as IList<GetRoleFunctionList_OfflineResult> ?? items.ToList();

            var _response = new ObservableCollection<GetRoleFunctionList_OfflineResult>(_items.ToList().Where(q => q.wParentCd == parentCd).OrderBy(q => q.wSort));
            if (_response.Any()) {
                foreach (var _item in _response) {
                    var _i = _item;
                    _item.Children = FormatMenuItem_Offline(_items, _i.wFunctionCd);
                    _item.ParentItem = _items.ToList().FirstOrDefault(q => q.wFunctionCd == parentCd);
                }
            }
            return _response;
        }

        private void OnClickCommand(object pItem) {

            //(GetRoleFunctionListResult

            if (wIsOffline) {
                GetRoleFunctionList_OfflineResult _r = (GetRoleFunctionList_OfflineResult)pItem;

                if (!string.IsNullOrEmpty(_r.wNamespace)) {
                    Messenger.Default.Send(new Base.Model.FunctionMessage {
                        pNamespace = _r.wNamespace,
                        pLibraryName = _r.wDllName,
                        pMenuFunctionCd = _r.wFunctionCd,
                        pActionType = ActionType.NAVIGATE,
                        pParam = new ModelBase() { bFunctionCd = _r.wFunctionCd }
                    });
                }

            } else {

                GetRoleFunctionListResult _r = (GetRoleFunctionListResult)pItem;

                if (!string.IsNullOrEmpty(_r.wNamespace)) {
                    Messenger.Default.Send(new Base.Model.FunctionMessage {
                        pNamespace = _r.wNamespace,
                        pLibraryName = _r.wDllName,
                        pMenuFunctionCd = _r.wFunctionCd,
                        pActionType = ActionType.NAVIGATE,
                        pParam = new ModelBase() { bFunctionCd = _r.wFunctionCd }
                    });
                }

            }
        }

        #endregion private functions
    }
}