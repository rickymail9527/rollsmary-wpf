using GalaSoft.MvvmLight.Messaging;

namespace RollsMary.Base.Model {
	public class UpdateCustExtRollRequestMessage : MessageBase {
		public string pCustomerID { get; set; }
	}
}
