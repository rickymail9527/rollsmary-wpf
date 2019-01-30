using System;
using System.Data;

namespace AcsFabric.Data.Attributes {

    public class ColumnDesc : Attribute {
        private string _ColumnName = "";
        private int _Length = 0;
        private int _Precision = 0;
        private int _Position = 9999;
        private int _Scale = 0;
        private SqlDbType _SqlType = SqlDbType.Variant;
        private bool _IsIdentity = false;
        private bool _DisplayOnly = true;
        private QueryOpEnum _QueryOp = QueryOpEnum.Equal;

        public ColumnDesc(string pColumnName) {
            this.ColumnName = pColumnName;
        }

        public ColumnDesc(string pColumnName, SqlDbType pType) {
            this.ColumnName = pColumnName;
            this.SqlType = pType;
        }

        public ColumnDesc(string pColumnName, Boolean pIsIdendity) {
            this.ColumnName = pColumnName;
            _SqlType = SqlDbType.Int;
            _IsIdentity = pIsIdendity;
        }

        public ColumnDesc(string pColumnName, SqlDbType pType, int pLength) {
            this.ColumnName = pColumnName;
            this.SqlType = pType;
            this.Length = pLength;
        }

        public ColumnDesc(string pColumnName, SqlDbType pType, int pPrecision, int pScale) {
            this.ColumnName = pColumnName;
            this.SqlType = pType;
            _Precision = pPrecision;
            _Scale = pScale;
        }

        public ColumnDesc(string pColumnName, SqlDbType pType, int pLength, int pPrecision, int pScale) {
            this.ColumnName = pColumnName;
            this.SqlType = pType;
            _Length = pLength;
            _Precision = pPrecision;
            _Scale = pScale;
        }

        public QueryOpEnum QueryOp {
            get { return _QueryOp; }
            set { _QueryOp = value; }
        }

        public string ColumnName {
            get { return _ColumnName; }
            set { _ColumnName = value; }
        }

        public SqlDbType SqlType {
            get { return _SqlType; }
            set { _SqlType = value; }
        }

        public int Length {
            get { return _Length; }
            set { _Length = value; }
        }

        public int Position {
            get { return _Position; }
            set { _Position = value; }
        }

        public int Precision {
            get { return _Precision; }
            set { _Precision = value; }
        }

        public int Scale {
            get { return _Scale; }
            set { _Scale = value; }
        }

        public bool IsIdentity {
            get { return _IsIdentity; }
            set { _IsIdentity = value; }
        }

        public bool DisplayOnly {
            get { return _DisplayOnly; }
            set { _DisplayOnly = value; }
        }
    }
}