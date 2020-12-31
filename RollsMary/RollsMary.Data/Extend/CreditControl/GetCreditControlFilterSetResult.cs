using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.CreditControlContext {

	public partial class GetCreditControlFilterSetResult {
		private decimal _wPercertage;
		private int _wRecordCount;
		private decimal _wTotIOUAmount;

		[DataMember]
		public decimal wPercertage {
			get {
				return _wPercertage;
			}

			set {
				_wPercertage = value;
			}
		}

		[DataMember]
		public int wRecordCount {
			get {
				return _wRecordCount;
			}

			set {
				_wRecordCount = value;
			}
		}

		[DataMember]
		public decimal wTotIOUAmount {
			get {
				return _wTotIOUAmount;
			}

			set {
				_wTotIOUAmount = value;
			}
		}
	}
}