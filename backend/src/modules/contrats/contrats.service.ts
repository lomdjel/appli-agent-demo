import {
  Injectable,
  Inject,
  NotFoundException,
  ForbiddenException,
} from '@nestjs/common';
import { Pool } from 'pg';
import { CreateContratDto } from './dto/create-contrat.dto';
import { UpdateContratDto } from './dto/update-contrat.dto';
import { LogsService } from '../logs/logs.service';
import { DATABASE_POOL } from '../../common/database/database.module';

@Injectable()
export class ContratsService {
  constructor(
    @Inject(DATABASE_POOL) private readonly pool: Pool,
    private readonly logsService: LogsService,
  ) {}

  async create(dto: CreateContratDto, agentUserId: string) {
    const client = await this.pool.connect();
    try {
      // Get agent id from user id
      const agentResult = await client.query(
        'SELECT id FROM agent WHERE id_user = $1',
        [agentUserId],
      );
      if (agentResult.rows.length === 0) {
        throw new ForbiddenException('Only agents can create contracts');
      }

      const result = await client.query(
        `INSERT INTO contrat (id_agent, id_sportif, id_type_contrat, date_debut, date_fin)
         VALUES ($1, $2, $3, $4, $5)
         RETURNING *`,
        [
          agentResult.rows[0].id,
          dto.sportifId,
          dto.typeContratId,
          dto.dateDebut,
          dto.dateFin,
        ],
      );

      this.logsService.createLog({
        userId: agentUserId,
        action: 'CREATE',
        entityType: 'contrat',
        entityId: result.rows[0].id,
        newValue: { sportifId: dto.sportifId, typeContratId: dto.typeContratId },
      }).catch(() => {});

      return this.findOne(result.rows[0].id, agentUserId, false, 'Agent');
    } finally {
      client.release();
    }
  }

  async findAll(userId: string, isAdmin: boolean, role?: string) {
    const client = await this.pool.connect();
    try {
      let query: string;
      let params: any[];

      if (isAdmin) {
        query = `
          SELECT c.*, tc.libelle as type_contrat,
                 u_agent.nom as agent_nom, u_agent.prenom as agent_prenom,
                 u_sportif.nom as sportif_nom, u_sportif.prenom as sportif_prenom,
                 u_sportif.email as sportif_email, a.nom as agence_nom
          FROM contrat c
          JOIN type_contrat tc ON c.id_type_contrat = tc.id
          JOIN agent a ON c.id_agent = a.id
          JOIN "user" u_agent ON a.id_user = u_agent.id
          JOIN sportif s ON c.id_sportif = s.id
          JOIN "user" u_sportif ON s.id_user = u_sportif.id
          ORDER BY c.created_at DESC
        `;
        params = [];
      } else if (role === 'Sportif') {
        query = `
          SELECT c.*, tc.libelle as type_contrat,
                 u_agent.nom as agent_nom, u_agent.prenom as agent_prenom,
                 u_sportif.nom as sportif_nom, u_sportif.prenom as sportif_prenom,
                 u_sportif.email as sportif_email
          FROM contrat c
          JOIN type_contrat tc ON c.id_type_contrat = tc.id
          JOIN agent a ON c.id_agent = a.id
          JOIN "user" u_agent ON a.id_user = u_agent.id
          JOIN sportif s ON c.id_sportif = s.id
          JOIN "user" u_sportif ON s.id_user = u_sportif.id
          WHERE s.id_user = $1
          ORDER BY c.created_at DESC
        `;
        params = [userId];
      } else {
        query = `
          SELECT c.*, tc.libelle as type_contrat,
                 u_agent.nom as agent_nom, u_agent.prenom as agent_prenom,
                 u_sportif.nom as sportif_nom, u_sportif.prenom as sportif_prenom,
                 u_sportif.email as sportif_email
          FROM contrat c
          JOIN type_contrat tc ON c.id_type_contrat = tc.id
          JOIN agent a ON c.id_agent = a.id
          JOIN "user" u_agent ON a.id_user = u_agent.id
          JOIN sportif s ON c.id_sportif = s.id
          JOIN "user" u_sportif ON s.id_user = u_sportif.id
          WHERE a.id_user = $1
          ORDER BY c.created_at DESC
        `;
        params = [userId];
      }

      const result = await client.query(query, params);
      return result.rows;
    } finally {
      client.release();
    }
  }

  async findOne(id: string, userId: string, isAdmin: boolean, role?: string) {
    const client = await this.pool.connect();
    try {
      const result = await client.query(
        `SELECT c.*, tc.libelle as type_contrat,
                u_agent.nom as agent_nom, u_agent.prenom as agent_prenom,
                u_sportif.nom as sportif_nom, u_sportif.prenom as sportif_prenom,
                u_sportif.email as sportif_email,
                a.id_user as agent_user_id,
                s.id_user as sportif_user_id
         FROM contrat c
         JOIN type_contrat tc ON c.id_type_contrat = tc.id
         JOIN agent a ON c.id_agent = a.id
         JOIN "user" u_agent ON a.id_user = u_agent.id
         JOIN sportif s ON c.id_sportif = s.id
         JOIN "user" u_sportif ON s.id_user = u_sportif.id
         WHERE c.id = $1`,
        [id],
      );

      if (result.rows.length === 0) {
        throw new NotFoundException('Contrat not found');
      }

      const contrat = result.rows[0];

      if (!isAdmin && contrat.agent_user_id !== userId && contrat.sportif_user_id !== userId) {
        throw new ForbiddenException('Access denied');
      }

      return contrat;
    } finally {
      client.release();
    }
  }

  async update(
    id: string,
    dto: UpdateContratDto,
    userId: string,
    isAdmin: boolean,
    role?: string,
  ) {
    const client = await this.pool.connect();
    try {
      await this.findOne(id, userId, isAdmin, role);

      const fields: string[] = [];
      const values: any[] = [];
      let paramIndex = 1;

      if (dto.statut !== undefined) {
        fields.push(`statut = $${paramIndex++}`);
        values.push(dto.statut);
      }
      if (dto.dateFin !== undefined) {
        fields.push(`date_fin = $${paramIndex++}`);
        values.push(dto.dateFin);
      }
      if (dto.signedAt !== undefined) {
        fields.push(`signed_at = $${paramIndex++}`);
        values.push(dto.signedAt);
      }
      if (dto.cancelledAt !== undefined) {
        fields.push(`cancelled_at = $${paramIndex++}`);
        values.push(dto.cancelledAt);
      }

      if (fields.length === 0) {
        return this.findOne(id, userId, isAdmin, role);
      }

      values.push(id);
      await client.query(
        `UPDATE contrat SET ${fields.join(', ')} WHERE id = $${paramIndex}`,
        values,
      );

      this.logsService.createLog({
        userId,
        action: 'UPDATE',
        entityType: 'contrat',
        entityId: id,
        newValue: dto,
      }).catch(() => {});

      return this.findOne(id, userId, isAdmin, role);
    } finally {
      client.release();
    }
  }

  async getTypeContrats() {
    const client = await this.pool.connect();
    try {
      const result = await client.query(
        'SELECT * FROM type_contrat ORDER BY libelle',
      );
      return result.rows;
    } finally {
      client.release();
    }
  }
}
