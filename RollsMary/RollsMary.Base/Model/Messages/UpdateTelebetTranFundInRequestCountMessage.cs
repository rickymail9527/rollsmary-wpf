using GalaSoft.MvvmLight.Messaging;


namespace RollsMary.Base.Model {
    public class UpdateTelebetTranFundInRequestCountMessage : MessageBase {
        public bool IsLocalChange { get; set; }

        public string Type { get; set; }

        public int Count { get; set; }

        public string UpdByName { get; set; }
    }
}
