using RollsMary.Models.RollsMaryService;
using RollsMary.Share.OptionItem;

namespace RollsMary.Models {

    public class PopupProfileMessage {

        public string PageName { get; set; }

        public mUsr User { get; set; }

        public AcsPageAction PageAction { get; set; }
    }
}