using System;

namespace RollsMary.SignalR.Model {
    public class DataAnalyseBaseModel {
        public long RowID { get; set; }

        /// <summary>
        /// DataType is set during Query Notification process
        /// </summary>
        public string DataType { get; set; }

        /// <summary>
        /// Company Number return from Analyse Query
        /// </summary>
        public int wCompNo { get; set; }

        public string wCageCodeIn { get; set; }

        /// <summary>
        /// Line Group return from Analyse Query
        /// </summary>
        public int wLineGrp { get; set; }

        /// <summary>
        /// Shift Date of the update
        /// </summary>
        public DateTime wShiftDate { get; set; }


        /// <summary>
        /// Shift of the update
        /// </summary>
        public char? wShift { get; set; }

        /// <summary>
        /// Date time when it being updated 
        /// </summary>
        public DateTime wUpdDt { get; set; }

        /// <summary>
        /// Name of user that perform action
        /// </summary>
        public string wUpdByName { get; set; }
    }
}
