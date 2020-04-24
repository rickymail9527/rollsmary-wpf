using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.ViewModel.Popup;
using System.Collections.Generic;

namespace RollsMary.Base.Model {
    public class BlackLstMessage : MessageBase {

        public string Title { get; set; }

        public List<BlackListItem> BlackList { get; set; }
    }
}
