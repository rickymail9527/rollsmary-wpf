using RollsMary.Base.Model;
using RollsMary.Share.Models;

namespace RollsMary.Master.Model {
    public class EditInterestRateMessage : ModelBase {

        public long RowId { get; set; }

        public char pActionType { get; set; }
    }
}
