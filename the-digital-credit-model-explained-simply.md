# The Digital Credit Model, Explained Simply

A structural credit model for perpetual preferred equity against Bitcoin

> A plain-English explainer of the paper **"Perpetual Preferred Equity Against Bitcoin: A Closed-Form Structural Credit Model"** (Jackson Fairbanks, 2026). It is also published at True North: <https://tnorth.com/digital-credit/the-digital-credit-model-explained-simply/>
>
> Full paper in this repository: [PDF](perpetual-preferred-equity-against-bitcoin-structural-credit-model.pdf), [Markdown](perpetual-preferred-equity-against-bitcoin-structural-credit-model.md). At True North, the home of the paper: <https://tnorth.com/research/perpetual-preferred-equity-against-bitcoin-structural-credit-model/>. On SSRN: <https://doi.org/10.2139/ssrn.7730198>. On arXiv: <https://arxiv.org/abs/2612.07739>
>
> If this explainer and the paper ever differ, the paper governs.

I believe that perpetual preferred equity issued against a Bitcoin reserve is a uniquely productive pairing of asset and liability. I think a 30-year mortgage is to real estate as perpetual preferred equity is to Bitcoin, and the pairing will be here and built upon for a long time to come.

Similar to other credit markets, it only seems right to have a structural credit model that describes the form of the instrument mathematically, for broader communication with institutions, LLMs and retail investors, and as a frame to be built upon. Thankfully, the math has already been well established and is decades old.

Perpetual preferred equity takes the structural form of a perpetual dividend stream with a chance of stopping.

Traditionally in credit, there is a maturity or a default mechanism. The principal amount is scheduled for repayment, or the holder has the right to compel repayment, so coverage of that principal amount is a natural credit measure.

Perpetual preferred equity, on the other hand, is perpetual and it is equity. There is no default mechanism, there is no scheduled redemption of notional, and no price path can compel one. Perpetual preferred equity makes dividend payments, and the core of its value is derived from those payments. Therefore the coverage of those dividend payments is the natural measure of forward solvency. The model measures the reserve’s ability to cover those dividend payments through Bitcoin Coverage Years (BCY), the years the reserve is able to cover in forward dividend payments. BCY is the Bitcoin reserve over the annual dividend payments.

The math takes the form of a risk-free perpetuity haircut by the risk the reserve can no longer cover the dividends. Obviously there are subtleties. All of credit analysis really revolves around what is the risk of not getting paid. The structural model focuses on the structure itself, and subtleties are left to future work. What is structural about Digital Credit is that perpetual preferred equity is issued against Bitcoin. Thus the structural model measures the coverage of dividend payments by the Bitcoin reserve, and under the standard geometric Brownian motion asset process, it takes a volatility input, and represents the present value of a perpetual dividend stream with a chance of stopping.

Every bit of the math is taken from Fischer Black and John Cox’s 1976 paper “Valuing Corporate Securities: Some Effects of Bond Indenture Provisions.”

This paper came shortly after, and is built upon, the Black-Scholes option pricing model, which famously won a Nobel Prize. Fischer Black, Myron Scholes and Robert Merton all collaborated on the present value of the right to purchase 100 shares at the strike price at the expiration date, which was kind of an opening feat for the quantitative revolution of finance. They priced the option, and that math is still being used today.

A year after they first published the Black-Scholes formula, Robert Merton took the same mathematical frame and applied it to credit.

Investing in debt structurally matches the form of going short a put. You give the company the right to sell you the assets at face value. If all goes well you collect your coupons and get your money. If it doesn’t, you gave the company the right to put you the assets that are left, below face value.

So this took the options formula and turned it into the present value of a coupon stream on the principal which, based on the chance of the assets being less than face value at maturity, has the risk of default, where I may only recover a fraction.

The issue here is that in the mathematical form of the original Black-Scholes formula, the options can only be exercised, or the “default event” can only happen, at maturity.

In reality, default can happen much earlier than maturity. Thus, in their 1976 paper, Fischer Black and John Cox added a first passage barrier to the mathematical form. Basically a level the assets covering the payments could reach, which was a breach and led to default.

So now there is an equation for the present value for a stream of payments with a chance of stopping between now and maturity, plus the recovery if those payments stop.

The final step is to get rid of the maturity, hence it’s perpetual, which actually makes the math much simpler. Fischer Black and John Cox published the math for the perpetual case in their 1976 paper.

Originally it was being applied to debt, but I’ve taken that math and made the relevant changes to apply it to perpetual preferred equity.

Both changes simplify the model. One removes an equation to back out the value and the volatility of assets, because with Bitcoin both can be read off the market. And the other sets the barrier on BCY and the recovery on breaching that barrier to zero so that the structural form represents perpetual preferred equity practically: Perpetual preferred equity is not debt; there is no default mechanism. And it is perpetual; there is no scheduled redemption of notional, and no coverage level requires one. The liquidation preference has a value, but is given no credit in the structural model.

Cash and capital markets access are not included. There is a breach based only on Bitcoin coverage of annual dividend payments. By convention in the structural model, breach is the Bitcoin reserve falling to 1 year of forward dividend payments, and recovery is set to zero.

Bitcoin Coverage Years (BCY) is the Bitcoin reserve over the annual dividend payments and is the main input in the model.

Besides that, the inputs are volatility and the discount rate. For the structural sake of the model and its integrity, there are no Bitcoin return or CAGR assumptions. In the price, the reserve drifts at the risk-free rate, just as the asset traditionally does in Black-Scholes models, and it diffuses under geometric Brownian motion according to the input volatility. This is an idealization of the reserve’s path through time, and any further calibration is an item of further work.

<p align="center">Model price = (c / r) × [ 1 − (1 / BCY)<sup>β</sup> ], with β = 2r / σ²</p>

c/r, the dividend over the discount rate, gives us the risk-free perpetuity. 1/BCY sets how close the reserve sits to a breach of coverage, where, in the model, dividends stop being paid. And the exponent, beta (2r over volatility squared), contains every path the reserve could take through time, most intuitively thought of as a Monte Carlo simulation. Together, (1/BCY)<sup>β</sup> gives us the discounted integral of the breach distribution. The haircut is not a probability. 1 minus the integral of the breach distribution gives us the discounted integral of the survival distribution, and multiplying it by the risk-free perpetuity results in the present value of the dividend streams up to breach in the model.

If you consider a Monte Carlo simulation, it’s like taking the present value of each different walk’s dividend stream until it breaches, and then taking the average.

There is a second output from the model, and that is Distance to Coverage Breach, which parallels Moody’s KMV’s Distance to Default. It is a log-scaled distance output: the standard deviations the reserve sits from coverage breach under a given volatility, time frame and starting coverage. Moody’s, a famous rating agency, has a Moody’s KMV model which is pretty renowned in the credit industry, and has a good score in prediction power. It is well understood that geometric Brownian motion, or a normal distribution of random walks, is an idealization of an asset’s process through time. Historically, this is handled through Distance to Default, which is mapped to historic default frequencies, to bypass the flaws of idealized distributions. Of course, there is no historical database of deferral frequencies for this instrument, but a log-scaled distance still has a multitude of applications and opens the doors for future work.

The price is a structural reference price for the present value of dividend payments with a chance of stopping. It is not a market price. The model prices coverage risk only, so a gap to the market is expected. In the model the reserve is never sold to fund dividend payments. Their funding lies outside the model, which is standard in the Black-Scholes lineage. A real issuer might have an incentive to act before the barrier. Neither output measures where distress begins or implies issuer actions.

There is a multitude of use cases for something of this sort: sensitivity analysis, attribution, relative pricing, tranche analysis, spread decomposition, hedge ratios and coverage monitoring, to name a few. I hope that it supports Digital Credit. I am open to supporting any future work, as well as entertaining any feedback.

Contact me on X: [@LongGamma](https://x.com/LongGamma)
