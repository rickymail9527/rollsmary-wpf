using System;

namespace RollsMary.Share.Models {

    public class ChipModel {
        public long RowID { get; set; }

        public string wCageCodeIn { get; set; }

        public string wChipCode { get; set; }

        public string wCName { get; set; }

        public int wCompNo { get; set; }

        public string wCurrCodeRelate { get; set; }

        public string wEName { get; set; }

        public string wSecretPlayGrpChip { get; set; }

        public string wStatus { get; set; }

        public Nullable<DateTime> wTerminateDate { get; set; }

        public Nullable<long> wUpdBy { get; set; }

        public Nullable<DateTime> wUpdDt { get; set; }

        public decimal wRollingRounding { get; set; }

    }
}