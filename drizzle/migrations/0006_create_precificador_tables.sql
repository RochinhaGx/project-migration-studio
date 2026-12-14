-- Precificador dentro do painel admin: configurações (taxas, impressoras, bobinas, insumos),
-- cálculos salvos e vendas registradas. Dados do negócio, compartilhados entre os admins.

CREATE TABLE IF NOT EXISTS public.precificador_config (
  id text PRIMARY KEY DEFAULT 'studio' CHECK (id = 'studio'),
  settings jsonb NOT NULL DEFAULT '{}'::jsonb,
  updated_at timestamptz NOT NULL DEFAULT now(),
  updated_by uuid
);

CREATE TABLE IF NOT EXISTS public.precificador_calculos (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  nome text NOT NULL CHECK (length(nome) BETWEEN 1 AND 150),
  custo numeric NOT NULL DEFAULT 0,
  preco_direto numeric NOT NULL DEFAULT 0,
  calculo jsonb NOT NULL,
  produto_ref uuid REFERENCES public.precificador_calculos(id) ON DELETE SET NULL,
  created_by uuid,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS precificador_calculos_created_idx ON public.precificador_calculos (created_at DESC);

CREATE TABLE IF NOT EXISTS public.precificador_vendas (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  calculo_id uuid REFERENCES public.precificador_calculos(id) ON DELETE SET NULL,
  nome text NOT NULL CHECK (length(nome) BETWEEN 1 AND 150),
  canal text NOT NULL CHECK (canal IN ('direct', 'shopee', 'tiktok')),
  quantidade integer NOT NULL CHECK (quantidade >= 1),
  preco_unitario numeric NOT NULL CHECK (preco_unitario >= 0),
  custo_unitario numeric NOT NULL DEFAULT 0,
  total numeric NOT NULL DEFAULT 0,
  lucro numeric NOT NULL DEFAULT 0,
  vendido_em timestamptz NOT NULL DEFAULT now(),
  observacao text CHECK (observacao IS NULL OR length(observacao) <= 300),
  created_by uuid,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS precificador_vendas_vendido_idx ON public.precificador_vendas (vendido_em DESC);

GRANT SELECT, INSERT, UPDATE, DELETE ON public.precificador_config, public.precificador_calculos, public.precificador_vendas TO authenticated;
GRANT ALL ON public.precificador_config, public.precificador_calculos, public.precificador_vendas TO service_role;

ALTER TABLE public.precificador_config ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.precificador_calculos ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.precificador_vendas ENABLE ROW LEVEL SECURITY;

-- Só administradores leem e escrevem; clientes da loja não têm acesso.
DROP POLICY IF EXISTS precificador_config_admin ON public.precificador_config;
CREATE POLICY precificador_config_admin ON public.precificador_config FOR ALL TO authenticated
  USING (public.has_role(auth.uid(), 'admin'::app_role)) WITH CHECK (public.has_role(auth.uid(), 'admin'::app_role));
DROP POLICY IF EXISTS precificador_calculos_admin ON public.precificador_calculos;
CREATE POLICY precificador_calculos_admin ON public.precificador_calculos FOR ALL TO authenticated
  USING (public.has_role(auth.uid(), 'admin'::app_role)) WITH CHECK (public.has_role(auth.uid(), 'admin'::app_role));
DROP POLICY IF EXISTS precificador_vendas_admin ON public.precificador_vendas;
CREATE POLICY precificador_vendas_admin ON public.precificador_vendas FOR ALL TO authenticated
  USING (public.has_role(auth.uid(), 'admin'::app_role)) WITH CHECK (public.has_role(auth.uid(), 'admin'::app_role));