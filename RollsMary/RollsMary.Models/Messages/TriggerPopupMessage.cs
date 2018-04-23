using RollsMary.Share.OptionItem;

namespace RollsMary.Models {

    public class TriggerPopupMessage {

        public object Data { get; set; }

        public string PopupScreenName { get; set; }

        public AcsPageAction PageAction { get; set; }
    }
}