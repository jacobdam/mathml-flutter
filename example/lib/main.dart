import 'package:flutter/material.dart';
import 'package:mathml_flutter/mathml_flutter.dart';

void main() {
  runApp(const ExampleApp());
}

class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Large Operator Tests',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const LargeOpTestPage(),
    );
  }
}

class LargeOpTestPage extends StatelessWidget {
  const LargeOpTestPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Large Operator Tests'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(bottom: 16),
              child: Text(
                'displayOperatorMinHeight = 1.8em\n'
                'Operators scale to first variant >= threshold, or largest if none.',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ),

            // ============================================================
            // SIMPLE PARENTHESES TEST
            // ============================================================
            _buildSection('Simple Parentheses - should be text-sized'),
            _buildTest(
              'Simple (x)',
              '(x)',
              '''<math><mrow><mo>(</mo><mi>x</mi><mo>)</mo></mrow></math>''',
              'Parentheses should match x height',
            ),
            _buildTest(
              'Simple (x+y)',
              '(x+y)',
              '''<math><mrow><mo>(</mo><mi>x</mi><mo>+</mo><mi>y</mi><mo>)</mo></mrow></math>''',
              'Parentheses should match text height',
            ),
            _buildTest(
              'Nested ((x))',
              '((x))',
              '''<math><mrow><mo>(</mo><mrow><mo>(</mo><mi>x</mi><mo>)</mo></mrow><mo>)</mo></mrow></math>''',
              'Both pairs should be similar size',
            ),

            const SizedBox(height: 24),

            // ============================================================
            // STRESS TEST - ULTIMATE COMPLEX FORMULA
            // ============================================================
            _buildSection('🔥 STRESS TEST - Ultimate Complex Formula'),

            _buildTest(
              'Matrix Equation with Everything',
              'A·x = b with inverse',
              '''<math display="block">
                <mrow>
                  <mrow>
                    <mo stretchy="true">[</mo>
                    <mtable>
                      <mtr>
                        <mtd><msub><mi>a</mi><mn>11</mn></msub></mtd>
                        <mtd><msub><mi>a</mi><mn>12</mn></msub></mtd>
                        <mtd><mo>⋯</mo></mtd>
                        <mtd><msub><mi>a</mi><mrow><mn>1</mn><mi>n</mi></mrow></msub></mtd>
                      </mtr>
                      <mtr>
                        <mtd><msub><mi>a</mi><mn>21</mn></msub></mtd>
                        <mtd><msub><mi>a</mi><mn>22</mn></msub></mtd>
                        <mtd><mo>⋯</mo></mtd>
                        <mtd><msub><mi>a</mi><mrow><mn>2</mn><mi>n</mi></mrow></msub></mtd>
                      </mtr>
                      <mtr>
                        <mtd><mo>⋮</mo></mtd>
                        <mtd><mo>⋮</mo></mtd>
                        <mtd><mo>⋱</mo></mtd>
                        <mtd><mo>⋮</mo></mtd>
                      </mtr>
                      <mtr>
                        <mtd><msub><mi>a</mi><mrow><mi>m</mi><mn>1</mn></mrow></msub></mtd>
                        <mtd><msub><mi>a</mi><mrow><mi>m</mi><mn>2</mn></mrow></msub></mtd>
                        <mtd><mo>⋯</mo></mtd>
                        <mtd><msub><mi>a</mi><mrow><mi>m</mi><mi>n</mi></mrow></msub></mtd>
                      </mtr>
                    </mtable>
                    <mo stretchy="true">]</mo>
                  </mrow>
                  <mrow>
                    <mo stretchy="true">[</mo>
                    <mtable>
                      <mtr><mtd><msub><mi>x</mi><mn>1</mn></msub></mtd></mtr>
                      <mtr><mtd><msub><mi>x</mi><mn>2</mn></msub></mtd></mtr>
                      <mtr><mtd><mo>⋮</mo></mtd></mtr>
                      <mtr><mtd><msub><mi>x</mi><mi>n</mi></msub></mtd></mtr>
                    </mtable>
                    <mo stretchy="true">]</mo>
                  </mrow>
                  <mo>=</mo>
                  <mrow>
                    <mo stretchy="true">[</mo>
                    <mtable>
                      <mtr><mtd><msub><mi>b</mi><mn>1</mn></msub></mtd></mtr>
                      <mtr><mtd><msub><mi>b</mi><mn>2</mn></msub></mtd></mtr>
                      <mtr><mtd><mo>⋮</mo></mtd></mtr>
                      <mtr><mtd><msub><mi>b</mi><mi>m</mi></msub></mtd></mtr>
                    </mtable>
                    <mo stretchy="true">]</mo>
                  </mrow>
                </mrow>
              </math>''',
              '4×4 matrix × 4×1 vector = 4×1 vector with stretchy brackets',
            ),

            _buildTest(
              'Schrödinger Equation',
              'iℏ ∂Ψ/∂t = ĤΨ',
              '''<math display="block">
                <mrow>
                  <mi>i</mi><mi>ℏ</mi>
                  <mfrac>
                    <mrow><mo>∂</mo><mi>Ψ</mi></mrow>
                    <mrow><mo>∂</mo><mi>t</mi></mrow>
                  </mfrac>
                  <mo>=</mo>
                  <mrow>
                    <mo stretchy="true">[</mo>
                    <mfrac>
                      <mrow><mo>−</mo><msup><mi>ℏ</mi><mn>2</mn></msup></mrow>
                      <mrow><mn>2</mn><mi>m</mi></mrow>
                    </mfrac>
                    <msup><mo>∇</mo><mn>2</mn></msup>
                    <mo>+</mo>
                    <mi>V</mi>
                    <mrow><mo>(</mo><mi mathvariant="bold">r</mi><mo>,</mo><mi>t</mi><mo>)</mo></mrow>
                    <mo stretchy="true">]</mo>
                  </mrow>
                  <mi>Ψ</mi>
                  <mrow><mo>(</mo><mi mathvariant="bold">r</mi><mo>,</mo><mi>t</mi><mo>)</mo></mrow>
                </mrow>
              </math>''',
              'Partial derivatives, fractions, superscripts, special symbols',
            ),

            _buildTest(
              'Fourier Transform with Integral',
              'F(ω) = ∫ f(t)e^(-iωt) dt',
              '''<math display="block">
                <mrow>
                  <mi>F</mi><mrow><mo>(</mo><mi>ω</mi><mo>)</mo></mrow>
                  <mo>=</mo>
                  <mfrac><mn>1</mn><msqrt><mrow><mn>2</mn><mi>π</mi></mrow></msqrt></mfrac>
                  <msubsup>
                    <mo>∫</mo>
                    <mrow><mo>−</mo><mi>∞</mi></mrow>
                    <mrow><mo>+</mo><mi>∞</mi></mrow>
                  </msubsup>
                  <mi>f</mi><mrow><mo>(</mo><mi>t</mi><mo>)</mo></mrow>
                  <msup>
                    <mi>e</mi>
                    <mrow><mo>−</mo><mi>i</mi><mi>ω</mi><mi>t</mi></mrow>
                  </msup>
                  <mi>d</mi><mi>t</mi>
                </mrow>
              </math>''',
              'Integral with limits, sqrt in fraction, exponential',
            ),

            _buildTest(
              'Maxwell Equations (Differential Form)',
              '∇·E = ρ/ε₀',
              '''<math display="block">
                <mtable>
                  <mtr>
                    <mtd><mo>∇</mo><mo>·</mo><mi mathvariant="bold">E</mi></mtd>
                    <mtd><mo>=</mo></mtd>
                    <mtd><mfrac><mi>ρ</mi><msub><mi>ε</mi><mn>0</mn></msub></mfrac></mtd>
                  </mtr>
                  <mtr>
                    <mtd><mo>∇</mo><mo>·</mo><mi mathvariant="bold">B</mi></mtd>
                    <mtd><mo>=</mo></mtd>
                    <mtd><mn>0</mn></mtd>
                  </mtr>
                  <mtr>
                    <mtd><mo>∇</mo><mo>×</mo><mi mathvariant="bold">E</mi></mtd>
                    <mtd><mo>=</mo></mtd>
                    <mtd><mo>−</mo><mfrac><mrow><mo>∂</mo><mi mathvariant="bold">B</mi></mrow><mrow><mo>∂</mo><mi>t</mi></mrow></mfrac></mtd>
                  </mtr>
                  <mtr>
                    <mtd><mo>∇</mo><mo>×</mo><mi mathvariant="bold">B</mi></mtd>
                    <mtd><mo>=</mo></mtd>
                    <mtd>
                      <msub><mi>μ</mi><mn>0</mn></msub>
                      <mrow>
                        <mo>(</mo>
                        <mi mathvariant="bold">J</mi>
                        <mo>+</mo>
                        <msub><mi>ε</mi><mn>0</mn></msub>
                        <mfrac><mrow><mo>∂</mo><mi mathvariant="bold">E</mi></mrow><mrow><mo>∂</mo><mi>t</mi></mrow></mfrac>
                        <mo>)</mo>
                      </mrow>
                    </mtd>
                  </mtr>
                </mtable>
              </math>''',
              'System of equations in table, partial derivatives, subscripts',
            ),

            _buildTest(
              'Continued Fraction (Golden Ratio)',
              'φ = 1 + 1/(1 + 1/(1 + ...))',
              '''<math display="block">
                <mrow>
                  <mi>φ</mi>
                  <mo>=</mo>
                  <mn>1</mn>
                  <mo>+</mo>
                  <mfrac>
                    <mn>1</mn>
                    <mrow>
                      <mn>1</mn>
                      <mo>+</mo>
                      <mfrac>
                        <mn>1</mn>
                        <mrow>
                          <mn>1</mn>
                          <mo>+</mo>
                          <mfrac>
                            <mn>1</mn>
                            <mrow>
                              <mn>1</mn>
                              <mo>+</mo>
                              <mfrac>
                                <mn>1</mn>
                                <mrow>
                                  <mn>1</mn>
                                  <mo>+</mo>
                                  <mo>⋱</mo>
                                </mrow>
                              </mfrac>
                            </mrow>
                          </mfrac>
                        </mrow>
                      </mfrac>
                    </mrow>
                  </mfrac>
                </mrow>
              </math>''',
              'Deeply nested fractions with decreasing font size',
            ),

            _buildTest(
              'Riemann Zeta and Gamma Functions',
              'ζ(s) = Σ 1/n^s = Π (1-p^(-s))^(-1)',
              '''<math display="block">
                <mrow>
                  <mi>ζ</mi><mrow><mo>(</mo><mi>s</mi><mo>)</mo></mrow>
                  <mo>=</mo>
                  <munderover>
                    <mo>∑</mo>
                    <mrow><mi>n</mi><mo>=</mo><mn>1</mn></mrow>
                    <mi>∞</mi>
                  </munderover>
                  <mfrac>
                    <mn>1</mn>
                    <msup><mi>n</mi><mi>s</mi></msup>
                  </mfrac>
                  <mo>=</mo>
                  <munderover>
                    <mo>∏</mo>
                    <mrow><mi>p</mi><mtext> prime</mtext></mrow>
                    <mrow></mrow>
                  </munderover>
                  <msup>
                    <mrow>
                      <mo>(</mo>
                      <mn>1</mn>
                      <mo>−</mo>
                      <msup><mi>p</mi><mrow><mo>−</mo><mi>s</mi></mrow></msup>
                      <mo>)</mo>
                    </mrow>
                    <mrow><mo>−</mo><mn>1</mn></mrow>
                  </msup>
                </mrow>
              </math>''',
              'Sum and product with limits, nested exponents',
            ),

            _buildTest(
              'Jacobian Matrix',
              'J = ∂(f,g)/∂(x,y)',
              '''<math display="block">
                <mrow>
                  <mi mathvariant="bold">J</mi>
                  <mo>=</mo>
                  <mfrac>
                    <mrow><mo>∂</mo><mrow><mo>(</mo><msub><mi>f</mi><mn>1</mn></msub><mo>,</mo><msub><mi>f</mi><mn>2</mn></msub><mo>,</mo><msub><mi>f</mi><mn>3</mn></msub><mo>)</mo></mrow></mrow>
                    <mrow><mo>∂</mo><mrow><mo>(</mo><msub><mi>x</mi><mn>1</mn></msub><mo>,</mo><msub><mi>x</mi><mn>2</mn></msub><mo>,</mo><msub><mi>x</mi><mn>3</mn></msub><mo>)</mo></mrow></mrow>
                  </mfrac>
                  <mo>=</mo>
                  <mrow>
                    <mo stretchy="true">[</mo>
                    <mtable>
                      <mtr>
                        <mtd><mfrac><mrow><mo>∂</mo><msub><mi>f</mi><mn>1</mn></msub></mrow><mrow><mo>∂</mo><msub><mi>x</mi><mn>1</mn></msub></mrow></mfrac></mtd>
                        <mtd><mfrac><mrow><mo>∂</mo><msub><mi>f</mi><mn>1</mn></msub></mrow><mrow><mo>∂</mo><msub><mi>x</mi><mn>2</mn></msub></mrow></mfrac></mtd>
                        <mtd><mfrac><mrow><mo>∂</mo><msub><mi>f</mi><mn>1</mn></msub></mrow><mrow><mo>∂</mo><msub><mi>x</mi><mn>3</mn></msub></mrow></mfrac></mtd>
                      </mtr>
                      <mtr>
                        <mtd><mfrac><mrow><mo>∂</mo><msub><mi>f</mi><mn>2</mn></msub></mrow><mrow><mo>∂</mo><msub><mi>x</mi><mn>1</mn></msub></mrow></mfrac></mtd>
                        <mtd><mfrac><mrow><mo>∂</mo><msub><mi>f</mi><mn>2</mn></msub></mrow><mrow><mo>∂</mo><msub><mi>x</mi><mn>2</mn></msub></mrow></mfrac></mtd>
                        <mtd><mfrac><mrow><mo>∂</mo><msub><mi>f</mi><mn>2</mn></msub></mrow><mrow><mo>∂</mo><msub><mi>x</mi><mn>3</mn></msub></mrow></mfrac></mtd>
                      </mtr>
                      <mtr>
                        <mtd><mfrac><mrow><mo>∂</mo><msub><mi>f</mi><mn>3</mn></msub></mrow><mrow><mo>∂</mo><msub><mi>x</mi><mn>1</mn></msub></mrow></mfrac></mtd>
                        <mtd><mfrac><mrow><mo>∂</mo><msub><mi>f</mi><mn>3</mn></msub></mrow><mrow><mo>∂</mo><msub><mi>x</mi><mn>2</mn></msub></mrow></mfrac></mtd>
                        <mtd><mfrac><mrow><mo>∂</mo><msub><mi>f</mi><mn>3</mn></msub></mrow><mrow><mo>∂</mo><msub><mi>x</mi><mn>3</mn></msub></mrow></mfrac></mtd>
                      </mtr>
                    </mtable>
                    <mo stretchy="true">]</mo>
                  </mrow>
                </mrow>
              </math>''',
              '3×3 matrix of partial derivatives with stretchy brackets',
            ),

            _buildTest(
              'Stokes Theorem',
              '∮ F·dr = ∬ (∇×F)·dS',
              '''<math display="block">
                <mrow>
                  <msub>
                    <mo>∮</mo>
                    <mi>C</mi>
                  </msub>
                  <mi mathvariant="bold">F</mi>
                  <mo>·</mo>
                  <mi>d</mi><mi mathvariant="bold">r</mi>
                  <mo>=</mo>
                  <msub>
                    <mo>∬</mo>
                    <mi>S</mi>
                  </msub>
                  <mrow>
                    <mo>(</mo>
                    <mo>∇</mo><mo>×</mo><mi mathvariant="bold">F</mi>
                    <mo>)</mo>
                  </mrow>
                  <mo>·</mo>
                  <mi>d</mi><mi mathvariant="bold">S</mi>
                </mrow>
              </math>''',
              'Contour and surface integrals, vector calculus',
            ),

            _buildTest(
              'Binomial Expansion',
              '(a+b)^n = Σ C(n,k) a^k b^(n-k)',
              '''<math display="block">
                <mrow>
                  <msup>
                    <mrow><mo>(</mo><mi>a</mi><mo>+</mo><mi>b</mi><mo>)</mo></mrow>
                    <mi>n</mi>
                  </msup>
                  <mo>=</mo>
                  <munderover>
                    <mo>∑</mo>
                    <mrow><mi>k</mi><mo>=</mo><mn>0</mn></mrow>
                    <mi>n</mi>
                  </munderover>
                  <mrow>
                    <mo>(</mo>
                    <mfrac linethickness="0">
                      <mi>n</mi>
                      <mi>k</mi>
                    </mfrac>
                    <mo>)</mo>
                  </mrow>
                  <msup><mi>a</mi><mi>k</mi></msup>
                  <msup><mi>b</mi><mrow><mi>n</mi><mo>−</mo><mi>k</mi></mrow></msup>
                </mrow>
              </math>''',
              'Binomial coefficient, sum with limits, exponents',
            ),

            _buildTest(
              'Rotation Matrix 3D',
              'R_z(θ)',
              '''<math display="block">
                <mrow>
                  <msub><mi mathvariant="bold">R</mi><mi>z</mi></msub>
                  <mrow><mo>(</mo><mi>θ</mi><mo>)</mo></mrow>
                  <mo>=</mo>
                  <mrow>
                    <mo stretchy="true">[</mo>
                    <mtable>
                      <mtr>
                        <mtd><mi>cos</mi><mi>θ</mi></mtd>
                        <mtd><mo>−</mo><mi>sin</mi><mi>θ</mi></mtd>
                        <mtd><mn>0</mn></mtd>
                      </mtr>
                      <mtr>
                        <mtd><mi>sin</mi><mi>θ</mi></mtd>
                        <mtd><mi>cos</mi><mi>θ</mi></mtd>
                        <mtd><mn>0</mn></mtd>
                      </mtr>
                      <mtr>
                        <mtd><mn>0</mn></mtd>
                        <mtd><mn>0</mn></mtd>
                        <mtd><mn>1</mn></mtd>
                      </mtr>
                    </mtable>
                    <mo stretchy="true">]</mo>
                  </mrow>
                </mrow>
              </math>''',
              '3×3 rotation matrix with trig functions',
            ),

            _buildTest(
              'ULTIMATE: Combined Monster Formula',
              'Everything at once',
              '''<math display="block">
                <mrow>
                  <munderover>
                    <mo>∑</mo>
                    <mrow><mi>n</mi><mo>=</mo><mn>0</mn></mrow>
                    <mi>∞</mi>
                  </munderover>
                  <mfrac>
                    <msup>
                      <mrow><mo>(</mo><mo>−</mo><mn>1</mn><mo>)</mo></mrow>
                      <mi>n</mi>
                    </msup>
                    <mrow><mi>n</mi><mo>!</mo></mrow>
                  </mfrac>
                  <msup>
                    <mrow>
                      <mo>(</mo>
                      <msubsup>
                        <mo>∫</mo>
                        <mn>0</mn>
                        <mi>x</mi>
                      </msubsup>
                      <msup><mi>e</mi><mrow><mo>−</mo><msup><mi>t</mi><mn>2</mn></msup></mrow></msup>
                      <mi>d</mi><mi>t</mi>
                      <mo>)</mo>
                    </mrow>
                    <mi>n</mi>
                  </msup>
                  <mo>=</mo>
                  <msqrt>
                    <mfrac>
                      <mi>π</mi>
                      <mrow>
                        <mo>|</mo>
                        <mtable>
                          <mtr>
                            <mtd><mn>1</mn></mtd>
                            <mtd><mi>x</mi></mtd>
                          </mtr>
                          <mtr>
                            <mtd><mi>x</mi></mtd>
                            <mtd><msup><mi>x</mi><mn>2</mn></msup></mtd>
                          </mtr>
                        </mtable>
                        <mo>|</mo>
                      </mrow>
                    </mfrac>
                  </msqrt>
                  <mo>⋅</mo>
                  <mroot>
                    <mrow>
                      <munderover>
                        <mo>∏</mo>
                        <mrow><mi>k</mi><mo>=</mo><mn>1</mn></mrow>
                        <mi>∞</mi>
                      </munderover>
                      <mfrac>
                        <msup><mi>k</mi><mn>2</mn></msup>
                        <mrow><msup><mi>k</mi><mn>2</mn></msup><mo>−</mo><msup><mi>x</mi><mn>2</mn></msup></mrow>
                      </mfrac>
                    </mrow>
                    <mn>3</mn>
                  </mroot>
                </mrow>
              </math>''',
              'Sum, product, integral, matrix, sqrt, cube root, nested everything',
            ),

            const SizedBox(height: 24),

            // ============================================================
            // COMPREHENSIVE TEST FORMULAS
            // ============================================================
            _buildSection('Comprehensive Test Formulas'),

            _buildTest(
              'Euler\'s Identity',
              'e^(iπ) + 1 = 0',
              '''<math display="block">
                <mrow>
                  <msup><mi>e</mi><mrow><mi>i</mi><mi>π</mi></mrow></msup>
                  <mo>+</mo>
                  <mn>1</mn>
                  <mo>=</mo>
                  <mn>0</mn>
                </mrow>
              </math>''',
              'Superscripts, operators, Greek letters',
            ),

            _buildTest(
              'Quadratic Formula',
              'x = (-b ± √(b²-4ac)) / 2a',
              '''<math display="block">
                <mrow>
                  <mi>x</mi>
                  <mo>=</mo>
                  <mfrac>
                    <mrow>
                      <mo>−</mo><mi>b</mi>
                      <mo>±</mo>
                      <msqrt>
                        <mrow>
                          <msup><mi>b</mi><mn>2</mn></msup>
                          <mo>−</mo>
                          <mn>4</mn><mi>a</mi><mi>c</mi>
                        </mrow>
                      </msqrt>
                    </mrow>
                    <mrow><mn>2</mn><mi>a</mi></mrow>
                  </mfrac>
                </mrow>
              </math>''',
              'Fractions, radicals, superscripts, ± operator',
            ),

            _buildTest(
              'Binomial Coefficient',
              'C(n,k) = n! / (k!(n-k)!)',
              '''<math display="block">
                <mrow>
                  <mrow><mo>(</mo><mfrac linethickness="0"><mi>n</mi><mi>k</mi></mfrac><mo>)</mo></mrow>
                  <mo>=</mo>
                  <mfrac>
                    <mrow><mi>n</mi><mo>!</mo></mrow>
                    <mrow>
                      <mi>k</mi><mo>!</mo>
                      <mrow><mo>(</mo><mi>n</mi><mo>−</mo><mi>k</mi><mo>)</mo></mrow>
                      <mo>!</mo>
                    </mrow>
                  </mfrac>
                </mrow>
              </math>''',
              'Binomial notation, factorials, nested parens',
            ),

            _buildTest(
              'Taylor Series for e^x',
              'e^x = Σ(x^n/n!)',
              '''<math display="block">
                <mrow>
                  <msup><mi>e</mi><mi>x</mi></msup>
                  <mo>=</mo>
                  <munderover>
                    <mo>∑</mo>
                    <mrow><mi>n</mi><mo>=</mo><mn>0</mn></mrow>
                    <mi>∞</mi>
                  </munderover>
                  <mfrac>
                    <msup><mi>x</mi><mi>n</mi></msup>
                    <mrow><mi>n</mi><mo>!</mo></mrow>
                  </mfrac>
                </mrow>
              </math>''',
              'Large operator, underover, infinity, fractions',
            ),

            _buildTest(
              'Integral with Limits',
              '∫[0,∞] e^(-x²) dx = √π/2',
              '''<math display="block">
                <mrow>
                  <msubsup>
                    <mo>∫</mo>
                    <mn>0</mn>
                    <mi>∞</mi>
                  </msubsup>
                  <msup><mi>e</mi><mrow><mo>−</mo><msup><mi>x</mi><mn>2</mn></msup></mrow></msup>
                  <mi>d</mi><mi>x</mi>
                  <mo>=</mo>
                  <mfrac>
                    <msqrt><mi>π</mi></msqrt>
                    <mn>2</mn>
                  </mfrac>
                </mrow>
              </math>''',
              'Integral, subscript/superscript limits, nested exponents',
            ),

            _buildTest(
              'Product Notation',
              '∏[k=1,n] (1 + x^k)',
              '''<math display="block">
                <mrow>
                  <munderover>
                    <mo>∏</mo>
                    <mrow><mi>k</mi><mo>=</mo><mn>1</mn></mrow>
                    <mi>n</mi>
                  </munderover>
                  <mrow>
                    <mo>(</mo>
                    <mn>1</mn>
                    <mo>+</mo>
                    <msup><mi>x</mi><mi>k</mi></msup>
                    <mo>)</mo>
                  </mrow>
                </mrow>
              </math>''',
              'Product operator, stretchy parens with content',
            ),

            _buildTest(
              'Matrix Determinant (2x2)',
              'det(A) = ad - bc',
              '''<math display="block">
                <mrow>
                  <mo>|</mo>
                  <mtable>
                    <mtr><mtd><mi>a</mi></mtd><mtd><mi>b</mi></mtd></mtr>
                    <mtr><mtd><mi>c</mi></mtd><mtd><mi>d</mi></mtd></mtr>
                  </mtable>
                  <mo>|</mo>
                  <mo>=</mo>
                  <mi>a</mi><mi>d</mi>
                  <mo>−</mo>
                  <mi>b</mi><mi>c</mi>
                </mrow>
              </math>''',
              'Matrix/table, vertical bars as delimiters',
            ),

            _buildTest(
              'Limit Definition',
              'lim[x→0] sin(x)/x = 1',
              '''<math display="block">
                <mrow>
                  <munder>
                    <mo>lim</mo>
                    <mrow><mi>x</mi><mo>→</mo><mn>0</mn></mrow>
                  </munder>
                  <mfrac>
                    <mrow><mi>sin</mi><mrow><mo>(</mo><mi>x</mi><mo>)</mo></mrow></mrow>
                    <mi>x</mi>
                  </mfrac>
                  <mo>=</mo>
                  <mn>1</mn>
                </mrow>
              </math>''',
              'Limit with underscript, function notation',
            ),

            _buildTest(
              'Nested Radicals',
              '√(1 + √(1 + √(1 + x)))',
              '''<math display="block">
                <msqrt>
                  <mrow>
                    <mn>1</mn>
                    <mo>+</mo>
                    <msqrt>
                      <mrow>
                        <mn>1</mn>
                        <mo>+</mo>
                        <msqrt>
                          <mrow>
                            <mn>1</mn>
                            <mo>+</mo>
                            <mi>x</mi>
                          </mrow>
                        </msqrt>
                      </mrow>
                    </msqrt>
                  </mrow>
                </msqrt>
              </math>''',
              'Deeply nested square roots',
            ),

            _buildTest(
              'Nth Root',
              '∛(x) and ∜(y)',
              '''<math display="block">
                <mrow>
                  <mroot>
                    <mi>x</mi>
                    <mn>3</mn>
                  </mroot>
                  <mo>+</mo>
                  <mroot>
                    <mi>y</mi>
                    <mn>4</mn>
                  </mroot>
                </mrow>
              </math>''',
              'Cube root and fourth root',
            ),

            _buildTest(
              'Complex Fraction',
              '(a/b) / (c/d) = ad/bc',
              '''<math display="block">
                <mrow>
                  <mfrac>
                    <mfrac><mi>a</mi><mi>b</mi></mfrac>
                    <mfrac><mi>c</mi><mi>d</mi></mfrac>
                  </mfrac>
                  <mo>=</mo>
                  <mfrac>
                    <mrow><mi>a</mi><mi>d</mi></mrow>
                    <mrow><mi>b</mi><mi>c</mi></mrow>
                  </mfrac>
                </mrow>
              </math>''',
              'Nested fractions (scriptlevel reduction)',
            ),

            _buildTest(
              'Multiple Integrals',
              '∭ f(x,y,z) dV',
              '''<math display="block">
                <mrow>
                  <mo>∭</mo>
                  <mi>f</mi>
                  <mrow><mo>(</mo><mi>x</mi><mo>,</mo><mi>y</mi><mo>,</mo><mi>z</mi><mo>)</mo></mrow>
                  <mi>d</mi><mi>V</mi>
                </mrow>
              </math>''',
              'Triple integral, function with multiple args',
            ),

            _buildTest(
              'Subscript and Superscript',
              'x_i^2 + y_j^2 = r^2',
              '''<math display="block">
                <mrow>
                  <msubsup><mi>x</mi><mi>i</mi><mn>2</mn></msubsup>
                  <mo>+</mo>
                  <msubsup><mi>y</mi><mi>j</mi><mn>2</mn></msubsup>
                  <mo>=</mo>
                  <msup><mi>r</mi><mn>2</mn></msup>
                </mrow>
              </math>''',
              'Combined subscript/superscript',
            ),

            _buildTest(
              'Set Notation',
              '{x ∈ ℝ | x > 0}',
              '''<math display="block">
                <mrow>
                  <mo>{</mo>
                  <mi>x</mi>
                  <mo>∈</mo>
                  <mi>ℝ</mi>
                  <mo>|</mo>
                  <mi>x</mi>
                  <mo>&gt;</mo>
                  <mn>0</mn>
                  <mo>}</mo>
                </mrow>
              </math>''',
              'Set builder notation, special symbols',
            ),

            _buildTest(
              'Big Union/Intersection',
              '⋃[i=1,n] A_i ∩ ⋂[j=1,m] B_j',
              '''<math display="block">
                <mrow>
                  <munderover>
                    <mo>⋃</mo>
                    <mrow><mi>i</mi><mo>=</mo><mn>1</mn></mrow>
                    <mi>n</mi>
                  </munderover>
                  <msub><mi>A</mi><mi>i</mi></msub>
                  <mo>∩</mo>
                  <munderover>
                    <mo>⋂</mo>
                    <mrow><mi>j</mi><mo>=</mo><mn>1</mn></mrow>
                    <mi>m</mi>
                  </munderover>
                  <msub><mi>B</mi><mi>j</mi></msub>
                </mrow>
              </math>''',
              'Big union/intersection operators',
            ),

            _buildTest(
              'Mixed Delimiters with Fraction',
              '⌊x/2⌋ + ⌈y/3⌉',
              '''<math display="block">
                <mrow>
                  <mrow>
                    <mo>⌊</mo>
                    <mfrac><mi>x</mi><mn>2</mn></mfrac>
                    <mo>⌋</mo>
                  </mrow>
                  <mo>+</mo>
                  <mrow>
                    <mo>⌈</mo>
                    <mfrac><mi>y</mi><mn>3</mn></mfrac>
                    <mo>⌉</mo>
                  </mrow>
                </mrow>
              </math>''',
              'Floor/ceiling with fractions - stretchy',
            ),

            _buildTest(
              'The Monster Formula',
              'Complex combined expression',
              '''<math display="block">
                <mrow>
                  <munderover>
                    <mo>∑</mo>
                    <mrow><mi>n</mi><mo>=</mo><mn>1</mn></mrow>
                    <mi>∞</mi>
                  </munderover>
                  <mfrac>
                    <mn>1</mn>
                    <msup><mi>n</mi><mn>2</mn></msup>
                  </mfrac>
                  <mo>=</mo>
                  <mfrac>
                    <msup><mi>π</mi><mn>2</mn></msup>
                    <mn>6</mn>
                  </mfrac>
                  <mo>,</mo>
                  <mspace width="1em"/>
                  <msubsup>
                    <mo>∫</mo>
                    <mn>0</mn>
                    <mi>∞</mi>
                  </msubsup>
                  <mfrac>
                    <msup><mi>x</mi><mrow><mi>s</mi><mo>−</mo><mn>1</mn></mrow></msup>
                    <mrow><msup><mi>e</mi><mi>x</mi></msup><mo>−</mo><mn>1</mn></mrow>
                  </mfrac>
                  <mi>d</mi><mi>x</mi>
                  <mo>=</mo>
                  <mi>Γ</mi>
                  <mrow><mo>(</mo><mi>s</mi><mo>)</mo></mrow>
                  <mi>ζ</mi>
                  <mrow><mo>(</mo><mi>s</mi><mo>)</mo></mrow>
                </mrow>
              </math>''',
              'Basel problem + Gamma/Zeta relation',
            ),

            const SizedBox(height: 24),

            // ============================================================
            // SUMMATION (∑) - variants: [1031, 1326], no variant >= 1800
            // Uses largest (1326), scale = 1.286
            // ============================================================
            _buildSection('Summation (∑) - scale 1.286x'),
            _buildComparison(
              'Summation: display vs inline',
              '''<math display="block"><mrow>
                <munderover>
                  <mo>∑</mo>
                  <mrow><mi>i</mi><mo>=</mo><mn>1</mn></mrow>
                  <mi>n</mi>
                </munderover>
                <msub><mi>a</mi><mi>i</mi></msub>
              </mrow></math>''',
              '''<math><mrow>
                <munderover>
                  <mo>∑</mo>
                  <mrow><mi>i</mi><mo>=</mo><mn>1</mn></mrow>
                  <mi>n</mi>
                </munderover>
                <msub><mi>a</mi><mi>i</mi></msub>
              </mrow></math>''',
              'Variants [1031, 1326] - none >= 1800, use 1326',
            ),

            _buildTest(
              'Double summation (display)',
              '∑∑ a_ij',
              '''<math display="block">
                <munderover>
                  <mo>∑</mo>
                  <mrow><mi>i</mi><mo>=</mo><mn>1</mn></mrow>
                  <mi>m</mi>
                </munderover>
                <munderover>
                  <mo>∑</mo>
                  <mrow><mi>j</mi><mo>=</mo><mn>1</mn></mrow>
                  <mi>n</mi>
                </munderover>
                <msub><mi>a</mi><mrow><mi>i</mi><mi>j</mi></mrow></msub>
              </math>''',
              'Both ∑ should be larger in display',
            ),

            // ============================================================
            // PRODUCT (∏) - variants: [1031, 1331], no variant >= 1800
            // Uses largest (1331), scale = 1.291
            // ============================================================
            _buildSection('Product (∏) - scale 1.291x'),
            _buildComparison(
              'Product: display vs inline',
              '''<math display="block"><mrow>
                <munderover>
                  <mo>∏</mo>
                  <mrow><mi>i</mi><mo>=</mo><mn>1</mn></mrow>
                  <mi>n</mi>
                </munderover>
                <msub><mi>x</mi><mi>i</mi></msub>
              </mrow></math>''',
              '''<math><mrow>
                <munderover>
                  <mo>∏</mo>
                  <mrow><mi>i</mi><mo>=</mo><mn>1</mn></mrow>
                  <mi>n</mi>
                </munderover>
                <msub><mi>x</mi><mi>i</mi></msub>
              </mrow></math>''',
              'Variants [1031, 1331] - none >= 1800, use 1331',
            ),

            // ============================================================
            // INTEGRAL (∫) - variants: [954, 2347], 2347 >= 1800 ✓
            // Uses 2347 (meets threshold), scale = 2.460
            // ============================================================
            _buildSection('Integral (∫) - scale 2.460x'),
            _buildComparison(
              'Integral: display vs inline',
              '''<math display="block"><mrow>
                <msubsup>
                  <mo>∫</mo>
                  <mn>0</mn>
                  <mn>1</mn>
                </msubsup>
                <mi>f</mi><mrow><mo>(</mo><mi>x</mi><mo>)</mo></mrow>
                <mi>d</mi><mi>x</mi>
              </mrow></math>''',
              '''<math><mrow>
                <msubsup>
                  <mo>∫</mo>
                  <mn>0</mn>
                  <mn>1</mn>
                </msubsup>
                <mi>f</mi><mrow><mo>(</mo><mi>x</mi><mo>)</mo></mrow>
                <mi>d</mi><mi>x</mi>
              </mrow></math>''',
              'Variants [954, 2347] - 2347 >= 1800 ✓',
            ),

            _buildTest(
              'Double integral (display)',
              '∬ f(x,y) dA',
              '''<math display="block">
                <msub>
                  <mo>∬</mo>
                  <mi>R</mi>
                </msub>
                <mi>f</mi><mrow><mo>(</mo><mi>x</mi><mo>,</mo><mi>y</mi><mo>)</mo></mrow>
                <mi>d</mi><mi>A</mi>
              </math>''',
              '∬ should be ~2.5x taller',
            ),

            _buildTest(
              'Triple integral - single glyph ∭',
              '∭ f dV',
              '''<math display="block">
                <msub>
                  <mo>∭</mo>
                  <mi>V</mi>
                </msub>
                <mi>f</mi>
                <mi>d</mi><mi>V</mi>
              </math>''',
              '∭ (U+222D) is a single glyph, scales 2.46x',
            ),

            _buildTest(
              'Triple integral - three separate ∫∫∫',
              '∫∫∫ f dV',
              '''<math display="block">
                <mo>∫</mo>
                <mo>∫</mo>
                <mo>∫</mo>
                <mi>f</mi>
                <mi>d</mi><mi>V</mi>
              </math>''',
              'All three ∫ should be SAME size (all 2.46x)',
            ),

            _buildComparison(
              'Three integrals with limits',
              '''<math display="block">
                <msubsup><mo>∫</mo><mn>0</mn><mn>1</mn></msubsup>
                <msubsup><mo>∫</mo><mn>0</mn><mn>1</mn></msubsup>
                <msubsup><mo>∫</mo><mn>0</mn><mn>1</mn></msubsup>
                <mi>f</mi>
                <mi>d</mi><mi>x</mi>
                <mi>d</mi><mi>y</mi>
                <mi>d</mi><mi>z</mi>
              </math>''',
              '''<math>
                <msubsup><mo>∫</mo><mn>0</mn><mn>1</mn></msubsup>
                <msubsup><mo>∫</mo><mn>0</mn><mn>1</mn></msubsup>
                <msubsup><mo>∫</mo><mn>0</mn><mn>1</mn></msubsup>
                <mi>f</mi>
                <mi>d</mi><mi>x</mi>
                <mi>d</mi><mi>y</mi>
                <mi>d</mi><mi>z</mi>
              </math>''',
              'All integrals at same level = same size',
            ),

            // ============================================================
            // COPRODUCT (∐) - variants: [1031, 1331]
            // ============================================================
            _buildSection('Coproduct (∐) - scale 1.291x'),
            _buildComparison(
              'Coproduct: display vs inline',
              '''<math display="block"><mrow>
                <munder>
                  <mo>∐</mo>
                  <mrow><mi>i</mi><mo>∈</mo><mi>I</mi></mrow>
                </munder>
                <msub><mi>A</mi><mi>i</mi></msub>
              </mrow></math>''',
              '''<math><mrow>
                <munder>
                  <mo>∐</mo>
                  <mrow><mi>i</mi><mo>∈</mo><mi>I</mi></mrow>
                </munder>
                <msub><mi>A</mi><mi>i</mi></msub>
              </mrow></math>''',
              'Variants [1031, 1331] - none >= 1800, use 1331',
            ),

            // ============================================================
            // N-ARY UNION (⋃) - variants: [1058, 1497]
            // ============================================================
            _buildSection('N-ary Union (⋃) - scale 1.415x'),
            _buildComparison(
              'Union: display vs inline',
              '''<math display="block"><mrow>
                <munderover>
                  <mo>⋃</mo>
                  <mrow><mi>i</mi><mo>=</mo><mn>1</mn></mrow>
                  <mi>n</mi>
                </munderover>
                <msub><mi>A</mi><mi>i</mi></msub>
              </mrow></math>''',
              '''<math><mrow>
                <munderover>
                  <mo>⋃</mo>
                  <mrow><mi>i</mi><mo>=</mo><mn>1</mn></mrow>
                  <mi>n</mi>
                </munderover>
                <msub><mi>A</mi><mi>i</mi></msub>
              </mrow></math>''',
              'Variants [1058, 1497] - none >= 1800, use 1497',
            ),

            // ============================================================
            // N-ARY INTERSECTION (⋂) - variants: [1057, 1497]
            // ============================================================
            _buildSection('N-ary Intersection (⋂) - scale 1.416x'),
            _buildComparison(
              'Intersection: display vs inline',
              '''<math display="block"><mrow>
                <munderover>
                  <mo>⋂</mo>
                  <mrow><mi>i</mi><mo>=</mo><mn>1</mn></mrow>
                  <mi>n</mi>
                </munderover>
                <msub><mi>A</mi><mi>i</mi></msub>
              </mrow></math>''',
              '''<math><mrow>
                <munderover>
                  <mo>⋂</mo>
                  <mrow><mi>i</mi><mo>=</mo><mn>1</mn></mrow>
                  <mi>n</mi>
                </munderover>
                <msub><mi>A</mi><mi>i</mi></msub>
              </mrow></math>''',
              'Variants [1057, 1497] - none >= 1800, use 1497',
            ),

            // ============================================================
            // N-ARY AND (⋀) - variants: [1047, 1487]
            // ============================================================
            _buildSection('N-ary And (⋀) - scale 1.420x'),
            _buildComparison(
              'And: display vs inline',
              '''<math display="block"><mrow>
                <munderover>
                  <mo>⋀</mo>
                  <mrow><mi>i</mi><mo>=</mo><mn>1</mn></mrow>
                  <mi>n</mi>
                </munderover>
                <msub><mi>p</mi><mi>i</mi></msub>
              </mrow></math>''',
              '''<math><mrow>
                <munderover>
                  <mo>⋀</mo>
                  <mrow><mi>i</mi><mo>=</mo><mn>1</mn></mrow>
                  <mi>n</mi>
                </munderover>
                <msub><mi>p</mi><mi>i</mi></msub>
              </mrow></math>''',
              'Variants [1047, 1487] - none >= 1800, use 1487',
            ),

            // ============================================================
            // N-ARY OR (⋁) - variants: [1047, 1487]
            // ============================================================
            _buildSection('N-ary Or (⋁) - scale 1.420x'),
            _buildComparison(
              'Or: display vs inline',
              '''<math display="block"><mrow>
                <munderover>
                  <mo>⋁</mo>
                  <mrow><mi>i</mi><mo>=</mo><mn>1</mn></mrow>
                  <mi>n</mi>
                </munderover>
                <msub><mi>p</mi><mi>i</mi></msub>
              </mrow></math>''',
              '''<math><mrow>
                <munderover>
                  <mo>⋁</mo>
                  <mrow><mi>i</mi><mo>=</mo><mn>1</mn></mrow>
                  <mi>n</mi>
                </munderover>
                <msub><mi>p</mi><mi>i</mi></msub>
              </mrow></math>''',
              'Variants [1047, 1487] - none >= 1800, use 1487',
            ),

            // ============================================================
            // COMPLEX EXPRESSIONS
            // ============================================================
            _buildSection('Complex Expressions'),

            _buildTest(
              'Mixed: Sum + Product + Integral',
              '∑ + ∏ + ∫',
              '''<math display="block">
                <munderover>
                  <mo>∑</mo>
                  <mrow><mi>i</mi><mo>=</mo><mn>1</mn></mrow>
                  <mi>n</mi>
                </munderover>
                <mo>+</mo>
                <munderover>
                  <mo>∏</mo>
                  <mrow><mi>j</mi><mo>=</mo><mn>1</mn></mrow>
                  <mi>m</mi>
                </munderover>
                <mo>+</mo>
                <msubsup>
                  <mo>∫</mo>
                  <mn>0</mn>
                  <mn>1</mn>
                </msubsup>
              </math>''',
              '∑≈1.3x, ∏≈1.3x, ∫≈2.5x (different scales)',
            ),

            _buildTest(
              'Nested: Sum of integrals',
              '∑∫ f_i dx',
              '''<math display="block">
                <munderover>
                  <mo>∑</mo>
                  <mrow><mi>i</mi><mo>=</mo><mn>1</mn></mrow>
                  <mi>n</mi>
                </munderover>
                <msubsup>
                  <mo>∫</mo>
                  <msub><mi>a</mi><mi>i</mi></msub>
                  <msub><mi>b</mi><mi>i</mi></msub>
                </msubsup>
                <msub><mi>f</mi><mi>i</mi></msub>
                <mrow><mo>(</mo><mi>x</mi><mo>)</mo></mrow>
                <mi>d</mi><mi>x</mi>
              </math>''',
              'Both operators should be larger',
            ),

            _buildTest(
              'Euler formula with sum',
              'e^x = ∑ x^n/n!',
              '''<math display="block">
                <msup><mi>e</mi><mi>x</mi></msup>
                <mo>=</mo>
                <munderover>
                  <mo>∑</mo>
                  <mrow><mi>n</mi><mo>=</mo><mn>0</mn></mrow>
                  <mo>∞</mo>
                </munderover>
                <mfrac>
                  <msup><mi>x</mi><mi>n</mi></msup>
                  <mrow><mi>n</mi><mo>!</mo></mrow>
                </mfrac>
              </math>''',
              'Summation with infinity limit',
            ),

            _buildTest(
              'Gaussian integral',
              '∫ e^(-x²) dx = √π',
              '''<math display="block">
                <msubsup>
                  <mo>∫</mo>
                  <mrow><mo>-</mo><mo>∞</mo></mrow>
                  <mo>∞</mo>
                </msubsup>
                <msup>
                  <mi>e</mi>
                  <mrow><mo>-</mo><msup><mi>x</mi><mn>2</mn></msup></mrow>
                </msup>
                <mi>d</mi><mi>x</mi>
                <mo>=</mo>
                <msqrt><mi>π</mi></msqrt>
              </math>''',
              'Integral with infinity limits',
            ),

            // ============================================================
            // VERY LARGE OPERATORS - Testing with stretched delimiters
            // ============================================================
            _buildSection('Very Large - Stretchy Delimiters'),

            _buildTest(
              'Large parentheses with fraction',
              '( x/y )',
              '''<math display="block">
                <mrow>
                  <mo stretchy="true">(</mo>
                  <mfrac><mi>x</mi><mi>y</mi></mfrac>
                  <mo stretchy="true">)</mo>
                </mrow>
              </math>''',
              'Parentheses should stretch to match fraction height',
            ),

            _buildTest(
              'Large brackets with stacked fraction',
              '[ a/b + c/d ]',
              '''<math display="block">
                <mrow>
                  <mo stretchy="true">[</mo>
                  <mfrac>
                    <mrow><mi>a</mi><mo>+</mo><mi>b</mi></mrow>
                    <mrow><mi>c</mi><mo>+</mo><mi>d</mi></mrow>
                  </mfrac>
                  <mo stretchy="true">]</mo>
                </mrow>
              </math>''',
              'Brackets should stretch to match content',
            ),

            _buildTest(
              'Large braces with double fraction',
              '{ 1/(1+1/x) }',
              '''<math display="block">
                <mrow>
                  <mo stretchy="true">{</mo>
                  <mfrac>
                    <mn>1</mn>
                    <mrow>
                      <mn>1</mn>
                      <mo>+</mo>
                      <mfrac><mn>1</mn><mi>x</mi></mfrac>
                    </mrow>
                  </mfrac>
                  <mo stretchy="true">}</mo>
                </mrow>
              </math>''',
              'Braces should stretch to match nested fraction',
            ),

            _buildTest(
              'Very tall fraction with parens',
              '( 1 / (1 + 1/(1+1/x)) )',
              '''<math display="block">
                <mrow>
                  <mo stretchy="true">(</mo>
                  <mfrac>
                    <mn>1</mn>
                    <mrow>
                      <mn>1</mn>
                      <mo>+</mo>
                      <mfrac>
                        <mn>1</mn>
                        <mrow>
                          <mn>1</mn>
                          <mo>+</mo>
                          <mfrac><mn>1</mn><mi>x</mi></mfrac>
                        </mrow>
                      </mfrac>
                    </mrow>
                  </mfrac>
                  <mo stretchy="true">)</mo>
                </mrow>
              </math>''',
              'Very tall content - may need glyph assembly',
            ),

            _buildTest(
              'Angle brackets with matrix-like content',
              '⟨ a + b + c ⟩',
              '''<math display="block">
                <mrow>
                  <mo stretchy="true">⟨</mo>
                  <mtable>
                    <mtr><mtd><mi>a</mi></mtd></mtr>
                    <mtr><mtd><mi>b</mi></mtd></mtr>
                    <mtr><mtd><mi>c</mi></mtd></mtr>
                  </mtable>
                  <mo stretchy="true">⟩</mo>
                </mrow>
              </math>''',
              'Angle brackets with tall content',
            ),

            _buildTest(
              'Mixed delimiters with fraction',
              '[ ( { 1/x } ) ]',
              '''<math display="block">
                <mrow>
                  <mo stretchy="true">[</mo>
                  <mo stretchy="true">(</mo>
                  <mo stretchy="true">{</mo>
                  <mfrac><mn>1</mn><mi>x</mi></mfrac>
                  <mo stretchy="true">}</mo>
                  <mo stretchy="true">)</mo>
                  <mo stretchy="true">]</mo>
                </mrow>
              </math>''',
              'All delimiter types should stretch uniformly',
            ),

            _buildTest(
              'Floor and ceiling',
              '⌊x⌋ + ⌈y⌉',
              '''<math display="block">
                <mrow>
                  <mo stretchy="true">⌊</mo>
                  <mfrac><mi>x</mi><mn>2</mn></mfrac>
                  <mo stretchy="true">⌋</mo>
                  <mo>+</mo>
                  <mo stretchy="true">⌈</mo>
                  <mfrac><mi>y</mi><mn>3</mn></mfrac>
                  <mo stretchy="true">⌉</mo>
                </mrow>
              </math>''',
              'Floor and ceiling brackets with fractions',
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  static Widget _buildSection(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.indigo,
        ),
      ),
    );
  }

  static Widget _buildComparison(
    String title,
    String displayMathml,
    String inlineMathml,
    String note,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    children: [
                      const Text('Display', style: TextStyle(fontSize: 10, color: Colors.grey)),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.green.shade50,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: MathView(
                          mathml: displayMathml,
                          style: const MathViewStyle(fontSize: 24, color: Colors.black),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    children: [
                      const Text('Inline', style: TextStyle(fontSize: 10, color: Colors.grey)),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.orange.shade50,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: MathView(
                          mathml: inlineMathml,
                          style: const MathViewStyle(fontSize: 24, color: Colors.black),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              note,
              style: const TextStyle(fontSize: 10, color: Colors.green, fontStyle: FontStyle.italic),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTest(String title, String formula, String mathml, String expected) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Formula: $formula',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: MathView(
                  mathml: mathml,
                  style: const MathViewStyle(
                    fontSize: 24,
                    color: Colors.black,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Expected: $expected',
              style: const TextStyle(
                fontSize: 11,
                color: Colors.green,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
