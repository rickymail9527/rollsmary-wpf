using System;

namespace RollsMary.SignalR_PitPad.Helper {
    /// <summary>
    /// https://en.wikipedia.org/wiki/Exponential_backoff
    /// <br/>
    /// https://cloud.google.com/storage/docs/exponential-backoff#example_algorithm
    ///
    /// <para/>
    ///
    /// Formula:
    /// <code>
    /// (base ^ exponent) × factor + random([min, max])
    /// ^^^^^^^^^^^^^^^^^^^^^^^^^^   ^^^^^^^^^^^^^^^^^^
    /// Exponential Term             Random Term
    /// </code>
    /// </summary>
    public sealed class ExponentialBackoffWaitTime {
        /// <summary>
        /// Immutable.
        /// </summary>
        public sealed class WaitTimeOptions {
            public const double DefaultExponentialTermBase = 2.0;
            public const int DefaultExponentialTermMaxExponent = 20;
            public const int DefaultExponentialTermFactor = 1000;
            public const int DefaultExponentialTermMax = 60 * 1000;
            public const int DefaultRandomTermMin = 0;
            public const int DefaultRandomTermMax = 1000;

            public double ExponentialTermBase { get; }
            public int ExponentialTermMaxExponent { get; } // To avoid integer overflow.
            public int ExponentialTermFactor { get; } // In milliseconds.
            public int ExponentialTermMax { get; } // In milliseconds.
            public int RandomTermMin { get; } // In milliseconds.
            public int RandomTermMax { get; } // In milliseconds.

            public WaitTimeOptions() : this(
                DefaultExponentialTermBase,
                DefaultExponentialTermMaxExponent,
                DefaultExponentialTermFactor,
                DefaultExponentialTermMax,
                DefaultRandomTermMin,
                DefaultRandomTermMax) {
            }

            private WaitTimeOptions(double exponentialTermBase, int exponentialTermMaxExponent, int exponentialTermFactor, int exponentialTermMax, int randomTermMin, int randomTermMax) {
                ExponentialTermBase = exponentialTermBase;
                ExponentialTermMaxExponent = exponentialTermMaxExponent;
                ExponentialTermFactor = exponentialTermFactor;
                ExponentialTermMax = exponentialTermMax;
                RandomTermMin = randomTermMin;
                RandomTermMax = randomTermMax;
            }

#pragma warning disable format // @formatter:off
			public WaitTimeOptions WithExponentialTermBase(int exponentialTermBase)
			{return new WaitTimeOptions(exponentialTermBase, ExponentialTermMaxExponent, ExponentialTermFactor, ExponentialTermMax, RandomTermMin, RandomTermMax);}
			public WaitTimeOptions WithExponentialTermMaxExponent(int exponentialTermMaxExponent)
			{return new WaitTimeOptions(ExponentialTermBase, exponentialTermMaxExponent, ExponentialTermFactor, ExponentialTermMax, RandomTermMin, RandomTermMax);}
			public WaitTimeOptions WithExponentialTermFactor(int exponentialTermFactor)
			{return new WaitTimeOptions(ExponentialTermBase, ExponentialTermMaxExponent, exponentialTermFactor, ExponentialTermMax, RandomTermMin, RandomTermMax);}
			public WaitTimeOptions WithExponentialTermMax(int exponentialTermMax)
			{return new WaitTimeOptions(ExponentialTermBase, ExponentialTermMaxExponent, ExponentialTermFactor, exponentialTermMax, RandomTermMin, RandomTermMax);}
			public WaitTimeOptions WithRandomTermMin(int randomTermMin)
			{return new WaitTimeOptions(ExponentialTermBase, ExponentialTermMaxExponent, ExponentialTermFactor, ExponentialTermMax, randomTermMin, RandomTermMax);}
			public WaitTimeOptions WithRandomTermMax(int randomTermMax)
			{return new WaitTimeOptions(ExponentialTermBase, ExponentialTermMaxExponent, ExponentialTermFactor, ExponentialTermMax, RandomTermMin, randomTermMax);}
#pragma warning restore format // @formatter:on
        }

        private static readonly object __randomLock = new object();
        private static readonly Random __random = new Random();
        private readonly WaitTimeOptions __waitTimeOptions;

        // ******************************************************************************** //

        public ExponentialBackoffWaitTime(WaitTimeOptions waitTimeOptions) {
            __waitTimeOptions = waitTimeOptions ?? new WaitTimeOptions();
        }

        public int GetWaitTime(int retryCount) {
            if (retryCount <= 0) {
                return 0;
            }

            // Calculate wait time as per exponential backoff.
            int _waitTimeExponentialTermExponent = Math.Min(retryCount - 1, __waitTimeOptions.ExponentialTermMaxExponent);
            int _waitTimeExponentialTerm = (int) (Math.Pow(__waitTimeOptions.ExponentialTermBase, _waitTimeExponentialTermExponent) * __waitTimeOptions.ExponentialTermFactor);
            int _waitTimeRandomTerm = GetRandomInt(__waitTimeOptions.RandomTermMin, __waitTimeOptions.RandomTermMax);
            int _waitTime = Math.Min(_waitTimeExponentialTerm, __waitTimeOptions.ExponentialTermMax) + _waitTimeRandomTerm;

            return _waitTime;
        }

        /// <returns>[min, max]</returns>
        /// <exception cref="ArgumentException"><c>min > max</c></exception>
        private static int GetRandomInt(int min, int max) {
            if (min > max) throw new ArgumentException($"min > max: {min} > {max}");

            lock (__randomLock) {
                return __random.Next(min, max + 1);
            }
        }
    }
}
