using RollsMary.Share.Models;

namespace RollsMary.TeleBet.Model.Message {
	public class EditRemittanceTranMessage : ModelBase {
		public long RowId { get; set; }

		public char pActionType { get; set; }
	}
}
