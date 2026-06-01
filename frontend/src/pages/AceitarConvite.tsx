import { useState, useEffect } from 'react';
import { useNavigate, useSearchParams } from 'react-router-dom';
import { supabase } from '@/lib/supabase';
import { Button } from '@/components/ui/button';
import { Input } from '@/components/ui/input';
import { Label } from '@/components/ui/label';
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card';
import { AlertCircle, UserCheck } from 'lucide-react';

export default function AceitarConvite() {
  const navigate = useNavigate();
  const [searchParams] = useSearchParams();

  const tokenHash = searchParams.get('token_hash');
  const type = searchParams.get('type');

  const [nome, setNome] = useState('');
  const [password, setPassword] = useState('');
  const [passwordConf, setPasswordConf] = useState('');
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);

  // Validar que temos os parâmetros necessários
  const isValid = tokenHash && type === 'invite';

  useEffect(() => {
    if (!isValid) {
      // Link inválido ou expirado — redirecionar após breve delay
      const t = setTimeout(() => navigate('/login', { replace: true }), 3000);
      return () => clearTimeout(t);
    }
  }, [isValid, navigate]);

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError(null);

    if (!nome.trim()) { setError('O nome é obrigatório.'); return; }
    if (password !== passwordConf) { setError('As passwords não coincidem.'); return; }
    if (password.length < 6) { setError('A password deve ter pelo menos 6 caracteres.'); return; }

    setLoading(true);
    try {
      // 1. Verificar o OTP do convite (cria a sessão)
      const { error: otpError } = await supabase.auth.verifyOtp({
        token_hash: tokenHash!,
        type: 'invite',
      });

      if (otpError) throw new Error(otpError.message);

      // 2. Definir password e nome (o utilizador já tem sessão)
      const { error: updateError } = await supabase.auth.updateUser({
        password,
        data: { full_name: nome },
      });

      if (updateError) throw new Error(updateError.message);

      navigate('/', { replace: true });
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Erro ao aceitar convite.');
    } finally {
      setLoading(false);
    }
  };

  if (!isValid) {
    return (
      <div className="min-h-screen flex items-center justify-center bg-muted/30 p-4">
        <Card className="w-full max-w-md">
          <CardContent className="pt-6">
            <div className="flex items-start gap-3 text-sm bg-destructive/10 text-destructive p-4 rounded-lg border border-destructive/20">
              <AlertCircle className="h-5 w-5 shrink-0 mt-0.5" />
              <div>
                <p className="font-semibold">Link inválido ou expirado</p>
                <p className="mt-1 text-muted-foreground">A redirecionar para o login...</p>
              </div>
            </div>
          </CardContent>
        </Card>
      </div>
    );
  }

  return (
    <div className="min-h-screen flex items-center justify-center bg-muted/30 p-4">
      <Card className="w-full max-w-md">
        <CardHeader>
          <CardTitle className="flex items-center gap-2">
            <UserCheck className="h-5 w-5" /> Aceitar convite
          </CardTitle>
          <CardDescription>
            Define o teu nome e uma password para completar o registo.
          </CardDescription>
        </CardHeader>
        <CardContent>
          <form onSubmit={handleSubmit} className="space-y-4">
            <div className="space-y-2">
              <Label htmlFor="nome">O teu nome</Label>
              <Input
                id="nome"
                placeholder="Nome completo"
                value={nome}
                onChange={e => setNome(e.target.value)}
                required
              />
            </div>
            <div className="space-y-2">
              <Label htmlFor="password">Password</Label>
              <Input
                id="password"
                type="password"
                placeholder="Mínimo 6 caracteres"
                value={password}
                onChange={e => setPassword(e.target.value)}
                required
              />
            </div>
            <div className="space-y-2">
              <Label htmlFor="password-conf">Confirmar password</Label>
              <Input
                id="password-conf"
                type="password"
                placeholder="Repete a password"
                value={passwordConf}
                onChange={e => setPasswordConf(e.target.value)}
                required
              />
            </div>
            {error && <p className="text-sm text-destructive">{error}</p>}
            <Button type="submit" className="w-full" disabled={loading}>
              {loading ? 'A processar...' : 'Entrar na plataforma'}
            </Button>
          </form>
        </CardContent>
      </Card>
    </div>
  );
}
