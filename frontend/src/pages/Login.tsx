import { useState } from 'react';
import { useNavigate, Link } from 'react-router-dom';
import { useAuth } from '@/contexts/AuthContext';
import { supabase } from '@/lib/supabase';
import { Button } from '@/components/ui/button';
import { Input } from '@/components/ui/input';
import { Label } from '@/components/ui/label';
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card';
import { CheckCircle2 } from 'lucide-react';

export default function Login() {
  const navigate = useNavigate();
  const { signIn, user } = useAuth();
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [isForgotPassword, setIsForgotPassword] = useState(false);
  const [forgotPasswordSent, setForgotPasswordSent] = useState(false);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);

  // ─── Recuperação de password ──────────────────────────────────────────────

  const handleForgotPassword = async (e: React.FormEvent) => {
    e.preventDefault();
    setError(null);
    setLoading(true);
    try {
      const redirectTo = `${window.location.origin}/update-password`;
      const { error: err } = await supabase.auth.resetPasswordForEmail(email, { redirectTo });
      if (err) throw err;
      setForgotPasswordSent(true);
    } catch (e) {
      setError(e instanceof Error ? e.message : 'Erro ao enviar email de recuperação.');
    } finally {
      setLoading(false);
    }
  };

  // ─── Login ────────────────────────────────────────────────────────────────

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError(null);
    setLoading(true);
    try {
      const { error: err } = await signIn(email, password);
      if (err) { setError(err.message); return; }
      navigate('/', { replace: true });
    } catch (e) {
      const msg = e instanceof Error ? e.message : String(e);
      if (msg.includes('fetch') || msg.includes('network') || msg.includes('Failed')) {
        setError('Não foi possível contactar o servidor. Verifica a ligação e as variáveis de ambiente.');
      } else {
        setError(msg);
      }
    } finally {
      setLoading(false);
    }
  };

  if (user) {
    navigate('/', { replace: true });
    return null;
  }

  return (
    <div className="min-h-screen flex items-center justify-center bg-muted/30 p-4">
      <Card className="w-full max-w-md">
        <CardHeader>
          <CardTitle>Easy Going</CardTitle>
          <CardDescription>
            {isForgotPassword ? 'Recuperar password' : 'Entrar na aplicação'}
          </CardDescription>
        </CardHeader>
        <CardContent>

          {/* ── Modo: Esqueceu a password? ── */}
          {isForgotPassword && (
            forgotPasswordSent ? (
              <div className="space-y-4">
                <div className="flex items-start gap-3 text-sm bg-green-50 text-green-800 p-4 rounded-lg border border-green-200">
                  <CheckCircle2 className="h-5 w-5 shrink-0 mt-0.5" />
                  <p>
                    Email enviado para <strong>{email}</strong>.<br />
                    Verifica a caixa de entrada e clica no link para definir a nova password.
                  </p>
                </div>
                <Button
                  type="button"
                  variant="ghost"
                  className="w-full"
                  onClick={() => {
                    setIsForgotPassword(false);
                    setForgotPasswordSent(false);
                    setError(null);
                  }}
                >
                  Voltar ao login
                </Button>
              </div>
            ) : (
              <form onSubmit={handleForgotPassword} className="space-y-4">
                <p className="text-sm text-muted-foreground">
                  Introduz o teu email e receberás um link para definir uma nova password.
                </p>
                <div className="space-y-2">
                  <Label htmlFor="email-forgot">Email</Label>
                  <Input
                    id="email-forgot"
                    type="email"
                    placeholder="email@exemplo.pt"
                    value={email}
                    onChange={(e) => setEmail(e.target.value)}
                    required
                  />
                </div>
                {error && <p className="text-sm text-destructive">{error}</p>}
                <Button type="submit" className="w-full" disabled={loading}>
                  {loading ? 'A enviar...' : 'Enviar link de recuperação'}
                </Button>
                <Button
                  type="button"
                  variant="ghost"
                  className="w-full"
                  onClick={() => { setIsForgotPassword(false); setError(null); }}
                >
                  Voltar ao login
                </Button>
              </form>
            )
          )}

          {/* ── Modo: Login ── */}
          {!isForgotPassword && (
          <form onSubmit={handleSubmit} className="space-y-4">
            <div className="space-y-2">
              <Label htmlFor="email">Email</Label>
              <Input
                id="email"
                type="email"
                placeholder="email@exemplo.pt"
                value={email}
                onChange={(e) => setEmail(e.target.value)}
                required
              />
            </div>
            <div className="space-y-2">
              <Label htmlFor="password">Password</Label>
              <Input
                id="password"
                type="password"
                placeholder="••••••••"
                value={password}
                onChange={(e) => setPassword(e.target.value)}
                required
              />
            </div>
            {error && <p className="text-sm text-destructive">{error}</p>}
            <Button type="submit" className="w-full" disabled={loading}>
              {loading ? 'A processar...' : 'Entrar'}
            </Button>
            <button
              type="button"
              className="w-full text-sm text-muted-foreground hover:text-foreground transition-colors"
              onClick={() => { setIsForgotPassword(true); setError(null); }}
            >
              Esqueceu a password?
            </button>
            <div className="relative">
              <div className="absolute inset-0 flex items-center"><span className="w-full border-t" /></div>
              <div className="relative flex justify-center text-xs uppercase">
                <span className="bg-background px-2 text-muted-foreground">ou</span>
              </div>
            </div>
            <Link to="/criar-organizacao">
              <Button type="button" variant="outline" className="w-full">
                Criar nova organização
              </Button>
            </Link>
          </form>
          )}
        </CardContent>
      </Card>
    </div>
  );
}
