using RollsMary.Base.Model;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Base.ViewModel.UserControls {

    public class UcRoleViewModel : ViewModelBase, IShortItem {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcRoleViewModel>(TypeKey);
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.UCROLE;
            ModuleTitle = "Uc Role";
        }

        private List<mRoleModel> __clst = new List<mRoleModel>();
        public List<mRoleModel> RoleResult {
            get {
                                                                                                                if (SysInfo.mRole.Count > 0)
                __clst = SysInfo.mRole;

                __clst.Sort();
                return __clst;
            }
        }

        private string _wRoleCd;

        public string wRoleCd {
            get { return _wRoleCd; }
            set {
                Set(() => wRoleCd, ref _wRoleCd, value);
            }
        }

        public string ToString() {
            string _str = string.Empty;
            return _str;
        }

        public ShortSearchPanelItemModel ToShortItem() {
            string _desc = RoleResult.Where(s => s.wRoleCd == wRoleCd).Select(s => s.wTitle).FirstOrDefault();
            return new ShortSearchPanelItemModel() { ItemTitle = Lang.wRoleCd, ItemValue = _desc };
        }
    }
}