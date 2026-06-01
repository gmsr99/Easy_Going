import { useState } from 'react';
import { useNavigate, Link } from 'react-router-dom';
import { supabase } from '@/lib/supabase';
import { Button } from '@/components/ui/button';
import { Input } from '@/components/ui/input';
import { Label } from '@/components/ui/label';
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card';
import {
  Select, SelectContent, SelectItem, SelectTrigger, SelectValue,
} from '@/components/ui/select';
import { CheckCircle2, ArrowLeft, ArrowRight, Building2, User } from 'lucide-react';

const API_URL = import.meta.env.VITE_API_URL ?? 'http://localhost:8000';

type OrgTipo = 'ipss' | 'associacao' | 'empresa' | 'educacao';

const TIPO_LABELS: Record<OrgTipo, string> = {
  ipss: 'IPSS',
  associacao: 'Associação',
  empresa: 'Empresa',
  educacao: 'Instituição de Ensino',
};

export default function CriarOrganizacao() {
  const navigate = useNavigate();
  const [step, setStep] = useState<1 | 2>(1);

  // Step 1 — Organização
  const [orgNome, setOrgNome] = useState('');
  const [orgTipo, setOrgTipo] = useState<OrgTipo>('ipss');

  // Step 2 — Admin
  const [adminNome, setAdminNome] = useState('');
  const [adminEmail, setAdminEmail] = useState('');
  const [adminPassword, setAdminPassword] = useState('');
  const [adminPasswordConf, setAdminPasswordConf] = useState('');

  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [success, setSuccess] = useState(false);

  const handleStep1 = (e: React.FormEvent) => {
    e.preventDefault();
    setError(null);
    if (!orgNome.trim()) { setError('O nome da organização é obrigatório.'); return; }
    setStep(2);
  };

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError(null);

    if (adminPassword !== adminPasswordConf) {
      setError('As passwords não coincidem.');
      return;
    }
    if (adminPassword.length < 6) {
      setError('A password deve ter pelo menos 6 caracteres.');
      return;
    }

    setLoading(true);
    try {
      const res = await fetch(`${API_URL}/api/onboarding/registar`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          org_nome: orgNome,
          org_tipo: orgTipo,
          admin_nome: adminNome,
          admin_email: adminEmail,
          admin_password: adminPassword,
        }),
      });

      if (!res.ok) {
        const data = await res.json();
        throw new Error(data.detail || 'Erro ao criar organização.');
      }

      // Fazer login automaticamente após criação
      const { error: signInError } = await supabase.auth.signInWithPassword({
        email: adminEmail,
        password: adminPassword,
      });

      if (signInError) {
        // Conta criada mas login falhou — redirecionar para login manual
        setSuccess(true);
        return;
      }

      navigate('/', { replace: true });
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Erro inesperado.');
    } finally {
      setLoading(false);
    }
  };

  if (success) {
    return (
      <div className="min-h-screen flex items-center justify-center bg-muted/30 p-4">
        <Card className="w-full max-w-md">
          <CardContent className="pt-6 space-y-4">
            <div className="flex items-start gap-3 text-sm bg-green-50 text-green-800 p-4 rounded-lg border border-green-200">
              <CheckCircle2 className="h-5 w-5 shrink-0 mt-0.5" />
              <div>
                <p className="font-semibold">Organização criada com sucesso!</p>
                <p className="mt-1">Podes agora fazer login com as tuas credenciais.</p>
              </div>
            </div>
            <Button className="w-full" onClick={() => navigate('/login')}>
              Ir para o login
            </Button>
          </CardContent>
        </Card>
      </div>
    );
  }

  return (
    <div className="min-h-screen flex items-center justify-center bg-muted/30 p-4">
      <Card className="w-full max-w-md">
        <CardHeader>
          <div className="flex items-center gap-2 mb-1">
            <div className={`flex items-center justify-center w-7 h-7 rounded-full text-xs font-bold ${step >= 1 ? 'bg-primary text-primary-foreground' : 'bg-muted text-muted-foreground'}`}>
              1
            </div>
            <div className="flex-1 h-px bg-muted" />
            <div className={`flex items-center justify-center w-7 h-7 rounded-full text-xs font-bold ${step >= 2 ? 'bg-primary text-primary-foreground' : 'bg-muted text-muted-foreground'}`}>
              2
            </div>
          </div>
          <CardTitle className="flex items-center gap-2 mt-2">
            {step === 1 ? <><Building2 className="h-5 w-5" /> A tua organização</> : <><User className="h-5 w-5" /> Conta de administrador</>}
          </CardTitle>
          <CardDescription>
            {step === 1
              ? 'Dados da empresa, IPSS ou associação que vais gerir.'
              : 'Serás o administrador desta organização na plataforma.'}
          </CardDescription>
        </CardHeader>

        <CardContent>
          {/* Step 1 */}
          {step === 1 && (
            <form onSubmit={handleStep1} className="space-y-4">
              <div className="space-y-2">
                <Label htmlFor="org-nome">Nome da organização</Label>
                <Input
                  id="org-nome"
                  placeholder="Ex: IPSS Associação Esperança"
                  value={orgNome}
                  onChange={e => setOrgNome(e.target.value)}
                  required
                />
              </div>
              <div className="space-y-2">
                <Label htmlFor="org-tipo">Tipo</Label>
                <Select value={orgTipo} onValueChange={v => setOrgTipo(v as OrgTipo)}>
                  <SelectTrigger id="org-tipo">
                    <SelectValue />
                  </SelectTrigger>
                  <SelectContent>
                    {(Object.keys(TIPO_LABELS) as OrgTipo[]).map(k => (
                      <SelectItem key={k} value={k}>{TIPO_LABELS[k]}</SelectItem>
                    ))}
                  </SelectContent>
                </Select>
              </div>
              {error && <p className="text-sm text-destructive">{error}</p>}
              <Button type="submit" className="w-full">
                Continuar <ArrowRight className="ml-2 h-4 w-4" />
              </Button>
              <div className="text-center text-sm text-muted-foreground">
                Já tens conta?{' '}
                <Link to="/login" className="underline hover:text-foreground">Entrar</Link>
              </div>
            </form>
          )}

          {/* Step 2 */}
          {step === 2 && (
            <form onSubmit={handleSubmit} className="space-y-4">
              <div className="space-y-2">
                <Label htmlFor="admin-nome">O teu nome</Label>
                <Input
                  id="admin-nome"
                  placeholder="Nome completo"
                  value={adminNome}
                  onChange={e => setAdminNome(e.target.value)}
                  required
                />
              </div>
              <div className="space-y-2">
                <Label htmlFor="admin-email">Email</Label>
                <Input
                  id="admin-email"
                  type="email"
                  placeholder="email@exemplo.pt"
                  value={adminEmail}
                  onChange={e => setAdminEmail(e.target.value)}
                  required
                />
              </div>
              <div className="space-y-2">
                <Label htmlFor="admin-password">Password</Label>
                <Input
                  id="admin-password"
                  type="password"
                  placeholder="Mínimo 6 caracteres"
                  value={adminPassword}
                  onChange={e => setAdminPassword(e.target.value)}
                  required
                />
              </div>
              <div className="space-y-2">
                <Label htmlFor="admin-password-conf">Confirmar password</Label>
                <Input
                  id="admin-password-conf"
                  type="password"
                  placeholder="Repete a password"
                  value={adminPasswordConf}
                  onChange={e => setAdminPasswordConf(e.target.value)}
                  required
                />
              </div>
              {error && <p className="text-sm text-destructive">{error}</p>}
              <Button type="submit" className="w-full" disabled={loading}>
                {loading ? 'A criar...' : 'Criar organização'}
              </Button>
              <Button
                type="button"
                variant="ghost"
                className="w-full"
                onClick={() => { setStep(1); setError(null); }}
              >
                <ArrowLeft className="mr-2 h-4 w-4" /> Voltar
              </Button>
            </form>
          )}
        </CardContent>
      </Card>
    </div>
  );
}
