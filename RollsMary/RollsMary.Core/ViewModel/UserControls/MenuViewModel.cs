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
        private ObservableCollection<GetRoleFunctionListResult> __functionList;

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

        private RelayCommand<GetRoleFunctionListResult> __clickCommand;

        public RelayCommand<GetRoleFunctionListResult> ClickCommand {
            get {
                return __clickCommand ??
                       (__clickCommand =
                           new RelayCommand<GetRoleFunctionListResult>(OnClickCommand, item => !IsBusy)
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

        #endregion getters and setters

        #region private functions

        private void ResetData() {
            __isActive = false;
            __isBusy = false;
            __functionList = new ObservableCollection<GetRoleFunctionListResult>();
        }

        private async void LoadData() {
            //##test will change after-event of login
            GetRoleFunctionListRp _rp = await __repository.GetRoleFunctionListAsync(Share.Global.LoginInfo.wUserId);

            List<GetRoleFunctionListResult> _rtn = _rp.wLst.Where(w => w.wActionType == RoleFunctionActionType.MENU.ToString()).ToList();
            //List<RollsMary.Share.Models.RoleFunction> _convertList = new List<Share.Models.RoleFunction>();

            //_rp.wLst.ToList().ForEach(e => _convertList.Add(e.CastWithPropertyNames<RollsMary.Share.Models.RoleFunction>()));
            //Share.Global.LoginInfo.RoleFunctionList = _convertList;
            //Share.Global.LoginInfo.wLineGrp = "";
            //Share.Global.LoginInfo.wCompNo = 10;
            //Share.Global.LoginInfo.wCompMainNo = 10;
            //_rtn.Add(new GetRoleFunctionListResult() { wFunctionCd = "ROOT"});

            _rp.wLst = _rtn.ToArray();

            foreach (var _item in _rp.wLst) {
                _item.Title = Share.Utils.GetLangByKey("type" + _item.wFunctionCd + "_Core");
            }

            MenuItems = new ObservableCollection<GetRoleFunctionListResult>(FormatMenuItem(_rp.wLst, "ROOT"));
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

        private void OnClickCommand(GetRoleFunctionListResult pItem) {
            if (!string.IsNullOrEmpty(pItem.wNamespace)) {
                Messenger.Default.Send(new Base.Model.FunctionMessage {
                    pNamespace = pItem.wNamespace,
                    pLibraryName = pItem.wDllName,
                    pMenuFunctionCd = pItem.wFunctionCd,
                    pActionType = ActionType.NAVIGATE,
                    pParam = new ModelBase() { bFunctionCd = pItem.wFunctionCd }
                });
            }
        }

        #endregion private functions
    }
}