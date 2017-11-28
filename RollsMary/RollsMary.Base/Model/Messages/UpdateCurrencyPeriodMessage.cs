using GalaSoft.MvvmLight.Messaging;

namespace RollsMary.Base.Model {

    public class UpdateCurrencyPeriodMessage : MessageBase {
        public long pRowID { get; set; }
    }
}