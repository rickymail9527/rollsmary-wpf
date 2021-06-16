using RollsMary.Share.Models;

namespace RollsMary.TeleBet.Model.Message {
	public class EditChipTranMessage : ModelBase {
		public long RowId { get; set; }

		public char pActionType { get; set; }

		public string pTableName { get; set; }
	}
}
