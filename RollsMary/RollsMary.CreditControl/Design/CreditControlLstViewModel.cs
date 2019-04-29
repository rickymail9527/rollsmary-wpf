using GalaSoft.MvvmLight;
using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;

using RollsMary.Base.ViewModel;
using RollsMary.Base.Model;
using RollsMary.Share.Global;
using RollsMary.Share.Resources;

using System.Collections.ObjectModel;
using System.Collections.Generic;
using System.Linq;
using System.Windows.Input;


namespace RollsMary.CreditControl.Design {
    public class CreditControlLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public string AllTabHeader { get { return string.Format("{0} ({1})", Lang.txtAll, 1); } }
        public string NewCaseTabHeader { get { return string.Format("{0} ({1})", Lang.txtNewCase, 2); } }
        public string FollowCaseTabHeader { get { return string.Format("{0} ({1})", Lang.txtFollowCase, 3); } }
        public string BookMarkTabHeader { get { return string.Format("{0} ({1})", Lang.txtBookMarkCase, 4); } }
        public string BlackListTabHeader { get { return string.Format("{0} ({1})", Lang.txtBlackListCase, 5); } }


    }
}