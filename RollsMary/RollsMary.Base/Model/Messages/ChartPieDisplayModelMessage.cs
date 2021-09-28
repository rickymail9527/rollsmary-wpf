using GalaSoft.MvvmLight.Messaging;
using RollsMary.Share.Models.Chart;

namespace RollsMary.Base.Model.Messages {
    public class ChartPieDisplayModelMessage : MessageBase {

        public ChartPieDisplayModel model { get; set; }
        public string pYearMth { get; set; }

    }
}
